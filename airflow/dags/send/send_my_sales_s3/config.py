import os


OUTBOUND_INTEGRATIONS = os.getenv("SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB", "OUTBOUND_INTEGRATIONS")
RAW = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
STAGE = f"{RAW}.API.S3_STAGE_LOOKER_EXPORTS"


CONFIG = {
    "admin_panel_sales_crediting_bookings_live": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_bookings_live",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
        "keep_files_if_empty": True,
    },
    "admin_panel_sales_crediting_new_logos": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_new_logos",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
    "admin_panel_sales_crediting_arr_live": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_arr_live",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
        "keep_files_if_empty": True,
    },
}


def get_record_count_sql(table: str, database: str, schema: str) -> str:
    """
    Generate SQL to count records in a table.

    Args:
        table (str): The name of the Snowflake table.
        database (str): The database of the Snowflake table.
        schema (str): The schema of the Snowflake table.

    Returns:
        str: SQL query to count records in the specified table.
    """
    return f"SELECT COUNT(*) as record_count FROM {database}.{schema}.{table}"


def get_unload_sql(
    table: str,
    s3_path: str,
    file_format: str,
    stage: str,
    db: str,
    schema: str
) -> str:
    """
    Generate SQL to unload data from a Snowflake table to S3.

    Args:
        table (str): The name of the Snowflake table.
        s3_path (str): The S3 path where the data will be unloaded.
        file_format (str): The file format to use for unloading.
        stage (str): The Snowflake stage to use for unloading.
        db (str): The database of the Snowflake table.
        schema (str): The schema of the Snowflake table.

    Returns:
        str: SQL command to unload data from the specified table to S3.
    """

    return f"""
            COPY INTO @{stage}/{s3_path}/{table}
            from {db}.{schema}.{table}
            FILE_FORMAT = (
                FORMAT_NAME = '{file_format}'
                FIELD_OPTIONALLY_ENCLOSED_BY = '"'
                COMPRESSION = NONE
            )
            SINGLE = FALSE
            HEADER = TRUE
            max_file_size=10485760;
    """
