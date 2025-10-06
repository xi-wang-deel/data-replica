from deel_custom_packages.utils.airflow_utils import log, is_prod
from deel_custom_packages.utils.snowflake_utils import create_table, execute_query
from datetime import datetime
from typing import Any, Dict
import inspect
import os


def log_api_metadata(
    dag_id: str,
    task_id: str,
    request_method: str,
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
    warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "DEV")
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

    required_cols = list(inspect.signature(log_api_metadata).parameters.keys())
    required_cols.append("created_at")
    required_cols.sort()

    # LH - comented out this section as it generates ~22k queries per week (10k USD/ year).
    # see DP-2428 for more details.
    # select.dev alert:
    # https://select.dev/app/iawnckz-fk65371/workloads/query-patterns/SELECT/1af71b590479bc0fd3d0a152e1e34666?startDate=2025-06-28&endDate=2025-07-27

    # existing_cols = get_table_column_names(
    #     database=raw_db, schema_name=schema, table_name=table, role=role, warehouse=warehouse
    # )
    # existing_cols_lower = [col.lower() for col in existing_cols]
    # new_cols = {col: "varchar" for col in required_cols if col not in existing_cols_lower}
    # print(f"new_cols: {new_cols}, existing_cols: {existing_cols_lower}, required_cols: {required_cols}")
    # if new_cols:
    #     log.info(f"adding new columns to the {table} table")
    #     execute_query(
    #         query=f"""
    #             alter table {raw_db}.{schema}.{table}
    #             add column if not exists {', '.join([f'{col} {dtype}' for col, dtype in new_cols.items()])}
    #         """,
    #         warehouse=warehouse,
    #         role=role,
    #     )
    created_at = datetime.now()
    parameters = str(parameters) if parameters else None
    payload = str(payload) if payload else None
    request_method = request_method.upper()

    row = (
        # order matters. Should be alphabetically sorted
        created_at,
        dag_id,
        error_message,
        operator,
        parameters,
        payload,
        request_ended_at,
        request_method,
        request_started_at,
        rows_retrieved,
        status_code,
        task_id,
        url,
    )
    placeholders = ', '.join(['%s'] * len(required_cols))
    query = f"""
        insert into {raw_db}.{schema}.{table} ({", ".join(row for row in required_cols)}) values({placeholders})
    """
    log.info(f"writing the API metadata to the {table} table")
    execute_query(query=query, data=[row], warehouse=warehouse, role=role)


def resolve_nested_key(data: Dict[str, Any], key_path: str, delimiter: str = ".") -> Any:
    """
    Resolves a nested key in a dictionary using a key path string.

    Args:
        data (Dict[str, Any]): The dictionary to resolve the key path in.
        key_path (str): The key path, e.g., "bookings.data".
        delimiter (str): The delimiter separating keys in the key path. Default is ".".

    Returns:
        Any: The value at the specified key path, or None if the path does not exist.
    """
    if key_path:
        keys = key_path.split(delimiter)
        for key in keys:
            if isinstance(data, dict) and key in data:
                data = data[key]
            else:
                return None
        return data
    else:
        return data
