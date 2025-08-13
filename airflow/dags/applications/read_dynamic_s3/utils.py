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
default_file_format = "csv_format"
metadata_cols = ["file_name"]

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 7, 1),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}


jiffy_trc_file_format = """
    CREATE FILE FORMAT IF NOT EXISTS {raw_db}.{schema_name}.jiffy_trc_format
    TYPE = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '\"'
    RECORD_DELIMITER = '\\n'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    TRIM_SPACE = true
    ;
"""

master_tax_company_file_format = """
    CREATE FILE FORMAT IF NOT EXISTS {raw_db}.{schema_name}.mastertax_company_tax_format
    TYPE = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    ESCAPE_UNENCLOSED_FIELD = none
    ESCAPE = '\\\\'
    RECORD_DELIMITER = '\\n'
    FIELD_DELIMITER = '\\t'
    SKIP_HEADER = 1
    TRIM_SPACE = true
    ;
"""

file_formats = [
    {
        "integration_name": "mastertax_company_tax",
        "file_format_name": "mastertax_company_tax_format",
        "table_creation_file_type": "CSV_TAB_SEPARATED",
        "file_format_query": master_tax_company_file_format.format(raw_db=raw_db, schema_name=schema_name),
    },
    {
        "integration_name": "jiffy_trc",
        "file_format_name": "jiffy_trc_format",
        "table_creation_file_type": "CSV",
        "file_format_query": jiffy_trc_file_format.format(raw_db=raw_db, schema_name=schema_name),
    },
]


def get_file_format_details(file_format_name: str, item: str):
    """
    Get the file format name for the given integration name
    """
    try:
        format_config = [f for f in file_formats if f["file_format_name"] == file_format_name][0]
    except IndexError:
        raise IndexError(f"File format {file_format_name} not found")

    if item == "file_format_query":
        return format_config["file_format_query"]
    elif item == "table_creation_file_type":
        return format_config["table_creation_file_type"]
    else:
        raise ValueError(f"Invalid item {item}")


def create_stage(s3_url: str, stage_name: str, file_format_name: str = None):
    """
    Create an s3 stage in Snowflake for the specific stage name
    """
    file_format_name = file_format_name or default_file_format
    conn = Snowflake(snowflake_env="prod")
    create_stage = f"""
        create or replace stage {raw_db}.{schema_name}.{stage_name}
        url = {s3_url}
        storage_integration = {storage_integration}
        file_format = {raw_db}.{schema_name}.{file_format_name};
    """

    return conn.execute_query(create_stage, role=role, warehouse=warehouse)


def get_files_metadata(stage_name: str, file_path: str = None, file_format_name: str = None):
    """
    Returns the list of files in a given stage and their last modified date
    """
    if file_path:
        file_path = file_path.strip("/")
        file_location = f"@{raw_db}.{schema_name}.{stage_name}/{file_path}"
    else:
        file_location = f"@{raw_db}.{schema_name}.{stage_name}"
    file_format_name = file_format_name or default_file_format
    conn = Snowflake(snowflake_env="prod")
    files_query = f"""
        select
            split_part(METADATA$FILENAME, '/', -1) as file_name,
            METADATA$FILE_LAST_MODIFIED::timestamp_tz as last_modified,
            iff(
                try_cast(split_part(METADATA$FILENAME, '/', -2) as date) is not null,
                split_part(METADATA$FILENAME, '/', -2),
                NULL
            ) as folder_name
        from {file_location} (file_format => {raw_db}.{schema_name}.{file_format_name})
        group by 1, 2, 3
        """

    return conn.execute_query(files_query, role=role, warehouse=warehouse, returns_results=True)


def get_single_file_name(stage_name: str, file_path: str = None, file_format_name: str = None):
    """
    Get a single file name in the given stage
    """
    file_format_name = file_format_name or default_file_format
    files = get_files_metadata(stage_name=stage_name, file_path=file_path, file_format_name=file_format_name)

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


def create_table_from_file(
    table_name: str,
    stage_name: str,
    is_delta: bool,
    file_path: str = None,
    file_format_name: str = None,
):
    """
    Create a table from a file in a stage and add metadata columns
    """
    conn = Snowflake(snowflake_env="prod")
    file_name = get_single_file_name(stage_name=stage_name, file_path=file_path, file_format_name=file_format_name)
    if file_path:
        file_path = file_path.strip("/")
        file_location = f"@{raw_db}.{schema_name}.{stage_name}/{file_path}/{file_name}"
    else:
        file_location = f"@{raw_db}.{schema_name}.{stage_name}/{file_name}"
    drop_first = False
    if is_delta:
        table_name = f"{table_name}_delta"
        drop_first = True

    if file_format_name:
        file_type = get_file_format_details(file_format_name=file_format_name, item="table_creation_file_type")
    else:
        file_type = "CSV"

    conn.create_table(
        db=raw_db,
        schema=schema_name,
        table_name=table_name,
        drop_first=drop_first,
        file_location=file_location,
        file_type=file_type,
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
        file_path: str = None,
        file_pattern: str = None,
        is_delta: bool = True,
        file_format_name: str = None
        ):
    """
    Load data from a stage to a table in Snowflake
    """
    if is_delta:
        table_name = f"{table_name}_delta"
    if file_path:
        file_path = file_path.strip("/")
        file_location = f"@{raw_db}.{schema_name}.{stage_name}/{file_path}"
    else:
        file_location = f"@{raw_db}.{schema_name}.{stage_name}"
    file_format_name = file_format_name or default_file_format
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
                FILE_FORMAT => {raw_db}.{schema_name}.{file_format_name},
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


def get_all_variables() -> dict:
    """
    Get the variables for the given DAG
    """
    all_variables = Variable.get(key="read_dynamic_s3", default_var={}, deserialize_json=True)
    return all_variables


def get_last_ingested_folder(dag_id: str):
    """
    Get the last ingested folder date for the given DAG
    """
    all_variables = get_all_variables()
    dag_variables = all_variables.get(dag_id, {})
    return dag_variables.get("last_ingested_folder")


def set_last_ingested_folder(dag_id: str, date_folder_name: str):
    """
    Set the last ingested folder date for the given DAG
    """
    all_variables = get_all_variables()
    dag_variables = all_variables.get(dag_id, {})
    dag_variables["last_ingested_folder"] = date_folder_name
    all_variables[dag_id] = dag_variables
    log.info(f"Setting last_ingested_folder to {date_folder_name}")
    Variable.set(key="read_dynamic_s3", value=all_variables, serialize_json=True)
    log.info(f"Set last_ingested_folder to {date_folder_name} successfully")


def get_folders_to_ingest(
    dag_id: str,
    stage_name: str,
    date_format: str = "%Y-%m-%d",
    file_path: str = None,
    file_format_name: str = None,
    append_file_path: bool = True,
):
    """
    Get the folders to ingest for the given DAG
    """
    file_format_name = file_format_name or default_file_format
    last_ingested_folder = get_last_ingested_folder(dag_id) or "2020-01-01"
    print(f"getting files metadata for {stage_name} with file_path {file_path} and file_format_name {file_format_name}")
    files_metadata = get_files_metadata(stage_name=stage_name, file_path=file_path, file_format_name=file_format_name)
    folder_dates = [
        datetime.strptime(r["FOLDER_NAME"], date_format).date() for r in files_metadata if r["FOLDER_NAME"]
    ]
    new_folders = [
        f.strftime(date_format) for f in folder_dates if f > datetime.strptime(last_ingested_folder, date_format).date()
        ]

    if append_file_path:
        folders_to_ingest = [file_path + f for f in list(dict.fromkeys(new_folders))]
    else:
        folders_to_ingest = list(dict.fromkeys(new_folders))

    if folders_to_ingest:
        log.info(f"Found {len(folders_to_ingest)} new folders to ingest: {folders_to_ingest}")
    else:
        log.warning("No new folders to ingest, downsteam tasks will be skipped")

    return folders_to_ingest


def create_file_format(file_format_name: str):
    """
    Create a file format in Snowflake
    """
    print(f"file_format_name: {file_format_name}")
    if not file_format_name:
        log.warning("No file format name provided, no file format will be created")
        return

    conn = Snowflake(snowflake_env="prod")
    file_format_query = get_file_format_details(file_format_name=file_format_name, item="file_format_query")
    if not file_format_query:
        log.error(f"File format query not found for integration {file_format_name}")
        return

    return conn.execute_query(file_format_query, role=role, warehouse=warehouse)
