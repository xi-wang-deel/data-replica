from datetime import datetime, timedelta
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod, log
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import Snowflake
from tabulate import tabulate
import os

role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = "LOADING" if is_prod() else "DEV"
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
schema_name = "api"
storage_integration = "S3_DEEL_DATA_INTEG"
file_format = "csv_format"
metadata_cols = ["file_name"]

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 7, 1),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}


def create_stage(s3_url: str, stage_name: str):
    """
    Create an s3 stage in Snowflake for the specific stage name
    """
    conn = Snowflake(snowflake_env="prod")
    create_stage = f"""
        create stage if not exists {raw_db}.{schema_name}.{stage_name}
        url = {s3_url}
        storage_integration = {storage_integration}
        file_format = {raw_db}.{schema_name}.{file_format};
    """

    return conn.execute_query(create_stage, role=role, warehouse=warehouse)


def get_files_metadata(stage_name: str, folder_path: str = None):
    """
    Returns the list of files in a given stage and their last modified date
    """
    if folder_path:
        folder_path = folder_path.strip("/")
        file_location = f"@{raw_db}.{schema_name}.{stage_name}/{folder_path}"
    else:
        file_location = f"@{raw_db}.{schema_name}.{stage_name}"
    conn = Snowflake(snowflake_env="prod")
    files_query = f"""
        select
            split_part(METADATA$FILENAME, '/', -1) as file_name,
            METADATA$FILE_LAST_MODIFIED::timestamp_tz as last_modified
        from {file_location} (file_format => {raw_db}.{schema_name}.csv_format)
        group by 1, 2
        """

    return conn.execute_query(files_query, role=role, warehouse=warehouse, returns_results=True)


def get_single_file_name(stage_name: str, folder_path: str = None):
    """
    Get a single file name in the given stage
    """
    files = get_files_metadata(stage_name=stage_name, folder_path=folder_path)

    return files[0]["FILE_NAME"]


def get_column_names_and_position(table_name: str):
    """
    Get the column names and their ordinal position in the table
    """
    conn = Snowflake(snowflake_env="prod")
    query = f"""
        SELECT
            ordinal_position,
            column_name
        FROM {raw_db}.information_schema.columns
        WHERE table_schema = upper('{schema_name}')
        AND table_name = upper('{table_name}')
        AND column_name not in ({",".join(f"'{c.upper()}'" for c in metadata_cols)})
        ORDER BY ordinal_position::int
        ;
    """

    return conn.execute_query(query, role=role, warehouse=warehouse, returns_results=True)


def create_table_from_file(table_name: str, stage_name: str, is_delta: bool, folder_path: str = None):
    """
    Create a table from a file in a stage and add metadata columns
    """
    conn = Snowflake(snowflake_env="prod")
    file_name = get_single_file_name(stage_name=stage_name, folder_path=folder_path)
    if folder_path:
        folder_path = folder_path.strip("/")
        file_location = f"@{raw_db}.{schema_name}.{stage_name}/{folder_path}/{file_name}"
    else:
        file_location = f"@{raw_db}.{schema_name}.{stage_name}/{file_name}"
    drop_first = False
    if is_delta:
        table_name = f"{table_name}_delta"
        drop_first = True

    conn.create_table(
        db=raw_db,
        schema=schema_name,
        table_name=table_name,
        drop_first=drop_first,
        file_location=file_location,
        file_type="CSV",
    )

    conn.cast_columns_to_text(
        db=raw_db,
        schema=schema_name,
        table_name=table_name,
        role=role,
        warehouse=warehouse
    )

    for col in metadata_cols:
        conn.add_column(
            database=raw_db,
            schema_name=schema_name,
            table_name=table_name,
            col_name=col,
            role=role
        )

    if not is_delta:
        conn.add_column(
            database=raw_db,
            schema_name=schema_name,
            table_name=table_name,
            col_name="_AUDIT_CREATED_DATE",
            data_type="TIMESTAMP_TZ",
            role=role,
        )

        conn.add_column(
            database=raw_db,
            schema_name=schema_name,
            table_name=table_name,
            col_name="_AUDIT_CREATED_BY",
            role=role
        )

    return


def load_from_stage(
        table_name: str,
        stage_name: str,
        folder_path: str = None,
        file_pattern: str = None,
        is_delta: bool = True
        ):
    """
    Load data from a stage to a table in Snowflake
    """
    if is_delta:
        table_name = f"{table_name}_delta"
    if folder_path:
        folder_path = folder_path.strip("/")
        file_location = f"@{raw_db}.{schema_name}.{stage_name}/{folder_path}"
    else:
        file_location = f"@{raw_db}.{schema_name}.{stage_name}"
    conn = Snowflake(snowflake_env="prod")
    cols = get_column_names_and_position(table_name=table_name)
    cols_str = ", ".join(f'"{c["COLUMN_NAME"]}"' for c in cols)
    col_names_select = ", ".join(f'${c["ORDINAL_POSITION"]} as "{c["COLUMN_NAME"]}"' for c in cols)
    copy_query = f"""
        COPY INTO {raw_db}.{schema_name}.{table_name} ({cols_str}, {",".join(f'"{c.upper()}"' for c in metadata_cols)})
        FROM (
            SELECT {col_names_select},
                METADATA$FILENAME as file_name
            FROM {file_location}
            (
                FILE_FORMAT => {raw_db}.{schema_name}.csv_skip_header,
                PATTERN => '{file_pattern}'
            )
        )
    ;
    """
    copy_query_results = conn.execute_query(copy_query, role=role, warehouse=warehouse, returns_results=True)
    log.info("\n" + tabulate(copy_query_results, headers="keys", tablefmt="grid"))

    return


def merge_data(table_name: str):
    """
    Run query to merge data from delta table to the main table
    """
    conn = Snowflake(snowflake_env="prod")
    merge_query = conn.insert_delta_data(
        db=raw_db,
        table_name=table_name,
        unique_key="FILE_NAME",
        role=role,
        warehouse=warehouse
    )

    return merge_query


def drop_table(table_name: str, is_delta: bool = True):
    """
    Drop the given table
    """
    conn = Snowflake(snowflake_env="prod")
    if is_delta:
        table_name = f"{table_name}_delta"

    return conn.drop_table(
        db=raw_db,
        schema=schema_name,
        table_name=table_name,
        role=role,
        warehouse=warehouse
    )


def get_last_valid_date_str(files_expected_day: str, date_format: str = "%Y-%m-%d") -> str:
    """
    Returns the last valid date as a formatted string. If files_expected_day is "*", returns today's date.
    If files_expected_day is a weekday number (0=Sunday, ..., 6=Saturday), returns the last valid date for that day.

    Args:
        files_expected_day (str): "*" for daily, or weekday number as string (0=Sunday, ..., 6=Saturday)
        date_format (str): Format string for the output date (e.g. "%Y-%m-%d")

    Returns:
        str: Formatted date string
    """
    today = datetime.now().date()

    if files_expected_day == "*":
        return today.strftime(date_format)

    try:
        expected_day = int(files_expected_day)
        if not 0 <= expected_day <= 6:
            raise ValueError("Expected day must be between 0 (Monday) and 6 (Sunday)")
    except ValueError as e:
        raise ValueError(f"Invalid files_expected_day: {files_expected_day}") from e

    days_ago = (today.weekday() - expected_day + 1) % 7
    target_date = today - timedelta(days=days_ago)

    return target_date.strftime(date_format)


def get_folder_name(files_organized_by: str, **kwargs):
    """
    Returns the folder name based on the files_organized_by parameter
    """
    if files_organized_by == "date":
        try:
            files_folder_date_format = kwargs["files_folder_date_format"]
            files_expected_day = kwargs["files_expected_day"]
        except KeyError as e:
            raise KeyError(f"Missing required parameter: {e}") from e

        return get_last_valid_date_str(files_expected_day=files_expected_day, date_format=files_folder_date_format)

    return None
