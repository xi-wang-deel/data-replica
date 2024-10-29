from deel_custom_packages.utils.airflow_utils import log, is_prod
from deel_custom_packages.utils.snowflake_utils import create_table, execute_query
from datetime import datetime
import os


def log_api_metadata(
    dag_id: str,
    task_id: str,
    operator: str,
    url: str,
    rows_retrieved: int,
    request_started_at: datetime,
    request_ended_at: datetime,
    status_code: int,
    error_message: str,
    parameters: dict = None,
    payload: dict = None,
):
    """
    created API audit table and adds a row for the API call
    """
    api_audit_cols = {
        "dag_id": "varchar",
        "task_id": "varchar",
        "operator": "varchar",
        "url": "varchar",
        "parameters": "varchar",
        "payload": "varchar",
        "rows_retrieved": "integer",
        "request_started_at": "timestamp_tz",
        "request_ended_at": "timestamp_tz",
        "status_code": "integer",
        "error_message": "varchar",
        "created_at": "timestamp_tz"
    }
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
    role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
    table = "api_audit_log"
    schema = "api"

    log.info(f"creating {table} table")
    create_table(
        db=raw_db,
        schema=schema,
        table_name=table,
        cols_dict=api_audit_cols,
        warehouse=warehouse,
        role=role,
    )
    row = (
        dag_id,
        task_id,
        operator,
        url,
        str(parameters),
        str(payload),
        rows_retrieved,
        request_started_at,
        request_ended_at,
        status_code,
        error_message,
        datetime.now()
    )
    placeholders = ', '.join(['%s'] * len(api_audit_cols))
    query = f"""
        insert into {raw_db}.{schema}.{table} ({", ".join(row for row in api_audit_cols.keys())}) values({placeholders})
    """
    log.info(f"writing the API metadata to the {table} table")
    execute_query(query=query, data=[row], warehouse=warehouse, role=role)
