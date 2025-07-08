from airflow.models import Variable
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
            METADATA$FILE_LAST_MODIFIED::timestamp_tz as last_modified,
            iff(
                split_part(METADATA$FILENAME, '/', 2) != split_part(METADATA$FILENAME, '/', -1),
                split_part(METADATA$FILENAME, '/', 2),
                NULL
            ) as folder_name
        from {file_location} (file_format => {raw_db}.{schema_name}.csv_format)
        group by 1, 2, 3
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


def get_dag_variables(dag_name: str) -> dict:
    """
    Get the variables for the given DAG
    """
    all_variables = Variable.get(key="read_dynamic_s3", default_var={}, deserialize_json=True)
    return all_variables.get(dag_name, {})


def get_last_ingested_folder(dag_name: str):
    """
    Get the last ingested folder date for the given DAG
    """
    all_variables = get_dag_variables(dag_name)
    return all_variables.get("last_ingested_folder")


def set_last_ingested_folder(dag_name: str, folder_path: str):
    """
    Set the last ingested folder date for the given DAG
    """
    all_variables = get_dag_variables(dag_name)
    dag_variables = all_variables.get(dag_name, {})
    dag_variables["last_ingested_folder"] = folder_path
    all_variables[dag_name] = dag_variables
    log.info(f"Setting last_ingested_folder to {folder_path}")
    Variable.set(key="read_dynamic_s3", value=all_variables, serialize_json=True)
    log.info(f"Set last_ingested_folder to {folder_path} successfully")


def get_folders_to_ingest(dag_name: str, stage_name: str, date_format: str = "%Y-%m-%d"):
    """
    Get the folders to ingest for the given DAG
    """
    last_ingested_folder = get_last_ingested_folder(dag_name) or "2020-01-01"
    files_metadata = get_files_metadata(stage_name=stage_name)
    folder_dates = [
        datetime.strptime(r["FOLDER_NAME"], date_format).date() for r in files_metadata if r["FOLDER_NAME"]
    ]
    new_folders = [
        f.strftime(date_format) for f in folder_dates if f > datetime.strptime(last_ingested_folder, date_format).date()
        ]

    folders_to_ingest = list(dict.fromkeys(new_folders))

    if folders_to_ingest:
        log.info(f"Found {len(folders_to_ingest)} new folders to ingest: {folders_to_ingest}")
    else:
        log.warning("No new folders to ingest, downsteam tasks will be skipped")

    return folders_to_ingest
