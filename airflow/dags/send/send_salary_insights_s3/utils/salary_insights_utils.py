import os
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.utils.airflow_utils import is_prod, log


STAGE = "@S3_STAGE_LOOKER_EXPORTS"
CONFIG = [
    {
        "table_name": "outbound_integrations.dbt_s3_salary_insights.s3_all_active_contracts_org",
        "output_filename": "all_active_contracts_org",
        "file_format": "CSV_PIPE_SEPARATED",
        "s3_key": "external_data/salary_insights",
        "append_date": True,
    },
    {
        "table_name": "outbound_integrations.dbt_s3_salary_insights.s3_salary_insights",
        "output_filename": "salary_insights",
        "file_format": "CSV_PIPE_SEPARATED",
        "s3_key": "external_data/salary_insights",
        "append_date": True,
    },
    {
        "table_name": "outbound_integrations.dbt_s3_salary_insights.s3_salary_quarterly_trends",
        "output_filename": "salary_quarterly_trends",
        "file_format": "CSV_PIPE_SEPARATED",
        "s3_key": "external_data/salary_insights",
        "append_date": True,
    },
    {
        "table_name": "outbound_integrations.dbt_s3_salary_insights.s3_last_month_active_contracts",
        "output_filename": "last_month_active_contracts",
        "file_format": "CSV_PIPE_SEPARATED",
        "s3_key": "external_data/salary_insights",
        "append_date": True,
    },
]


def unload_to_s3(
    table_name,
    s3_key,
    file_format,
    stage,
    output_filename=None,
    role="UNLOADER",
    warehouse="INTEGRATIONS",
):

    db_prefix = "DEV_" if not is_prod() else ""
    if not output_filename:
        output_filename = table_name.split(".")[2]

    raw_db = os.getenv("SNOWFLAKE_RAW_DB")
    raw_db = "RAW"
    unload_sql = [
        f"""use {raw_db}.API""",
        f"""
                COPY INTO {stage}/{s3_key}/{output_filename}
                from {db_prefix}{table_name}
                FILE_FORMAT = (FORMAT_NAME = '{file_format}' )
                OVERWRITE = TRUE
                HEADER=TRUE
                max_file_size=104857600;
            """,
    ]
    log.info(f"Unloading data... \n {unload_sql[1]}")
    res = execute_query(
        unload_sql, role=role, warehouse=warehouse, returns_results=True
    )
    log.info(f"{table_name} successfully unloaded. here are the results\n {res}")
    return res
