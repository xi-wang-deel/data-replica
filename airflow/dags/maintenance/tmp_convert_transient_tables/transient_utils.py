from dataclasses import dataclass, asdict
from dbt.cli.main import dbtRunner, dbtRunnerResult
from dbt.contracts.graph.manifest import Manifest
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    execute_query,
    snowflake_connection,
)
from deel_custom_packages.utils.airflow_utils import is_prod
import os
import logging as log

log.basicConfig(level=log.INFO)


DB = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
AUDIT_TABLE = f"{DB}.data_team.migration_transient_to_table_audit"
# TODO: Use is_prod() to get the role and warehouse
ROLE = "DEVELOPER" if not is_prod() else "TRANSFORMER"
WAREHOUSE = "DEV" if not is_prod() else "TRANSFORMING"
AUDIT_COLS = {
    "table_name": "varchar",
    "dbt_transient": "boolean",
    "dbt_model_type": "varchar",
    "model_path": "varchar",
    "is_transient_before": "varchar",
    "row_count_before": "varchar",
    "retention_time_before": "varchar",
    "status": "varchar",
    "error_msg": "varchar",
    "is_transient_after": "varchar",
    "row_count_after": "varchar",
    "retention_time_after": "varchar",
    "_timestamp": "timestamp_NTZ DEFAULT current_timestamp",
}


@dataclass
class AuditTable:
    table_name: str
    dbt_transient: bool = None
    dbt_model_type: str = None
    model_path: str = None
    is_transient_before: str = None
    row_count_before: str = None
    retention_time_before: str = None
    status: str = None
    error_msg: str = None
    is_transient_after: str = None
    row_count_after: str = None
    retention_time_after: str = None


def create_audit_table():
    """Creates an audit table"""
    log.info("Creating audit table")

    create_table(
        db=DB,
        schema="data_team",
        table_name="migration_transient_to_table_audit",
        cols_dict=AUDIT_COLS,
        drop_first=True,
        role=ROLE,
        warehouse=WAREHOUSE,
    )
    # transformation.data_team.migration_transient_to_table_audit


def insert_audit_table(cols: str, data: list[tuple]):
    log.info("Loading audit table...")
    placeholders = ",".join(["%s"] * len(cols.split(",")))
    sql = f"""INSERT INTO {AUDIT_TABLE}({cols})
                values({placeholders})
    """
    log.info(f"Audit query:\n {sql}")
    execute_query(sql, role=ROLE, warehouse=WAREHOUSE, data=data)
    # call execute many with the list.
    log.info(f"{AUDIT_TABLE} Successfully loaded...")


def run_main_script(table_name, cursor):
    log.info(f"Running main script for table {table_name}")
    sql = f"""create or replace table {table_name}
             copy grants
             as
             select *
             from {table_name};
    """
    # sql_list = [sql.format(table) for table in table_list]
    cursor.execute(sql)


def get_manifest():
    res: dbtRunnerResult = dbtRunner().invoke(["parse"])
    if not res.result:
        print("NO MANIFEST!!")
    return res.result


def get_incremental_models_by_type(manifest: Manifest, type):
    return {
        f"{node.database}.{node.schema}.{node.name}".lower(): asdict(
            AuditTable(
                table_name=f"{node.database}.{node.schema}.{node.name}".lower(),
                is_transient_before=node.config._extra.get("transient", True),
                dbt_model_type=node.config.materialized,
                model_path=node.original_file_path,
            )
        )
        for node in manifest.nodes.values()
        if node.config.materialized == type and node.package_name == "snowflake"
    }


def get_current_table_details(table_dict: dict[str, dict], type: str = "before"):
    """Gets metadata from"""
    # group tables per db

    grouped_dict = {table.split(".")[0]: [] for table in table_dict.keys()}
    for table in table_dict.keys():
        db, schema, table_name = tuple(table.split("."))
        grouped_dict[db].append(f"'{schema}.{table_name}'")

    sql = """select lower(table_catalog || '.' || table_schema || '.' || table_name) as table_name,
             row_count,
             is_transient,
             retention_time
          from {db}.information_schema.tables
          where lower(table_schema || '.' || table_name) in ({table_string}) \n
    """
    sql_stmt = " union all ".join(
        [
            sql.format(db=db, table_string=",".join(table_list))
            for db, table_list in grouped_dict.items()
        ]
    )
    # print(sql_stmt)
    # print(grouped_dict.keys())
    results = execute_query(sql_stmt, returns_results=True)
    for row in results:
        tbl_name = row["TABLE_NAME"].lower()
        if type == "before":
            table_dict[tbl_name]["row_count_before"] = row["ROW_COUNT"]
            table_dict[tbl_name]["is_transient_before"] = row["IS_TRANSIENT"]
            table_dict[tbl_name]["retention_time_before"] = row["RETENTION_TIME"]
        else:
            table_dict[tbl_name]["row_count_after"] = row["ROW_COUNT"]
            table_dict[tbl_name]["is_transient_after"] = row["IS_TRANSIENT"]
            table_dict[tbl_name]["retention_time_after"] = row["RETENTION_TIME"]

        # more_data = [row["IS_TRANSIENT"], row["ROW_COUNT"], row["RETENTION_TIME"]]
        # table_dict[tbl_name] += more_data
    return table_dict


def load_audit(tables: dict[str, dict]):
    _, audit_table = list(tables.items())[0]
    log.info(f"keys: {_}")
    log.info(f"vals: {audit_table}")
    audit_cols = ",".join([col for col in audit_table.keys()])
    # audit_cols = ",".join([col for col in AUDIT_COLS.keys() if col != "_timestamp"])
    audit_values = tables.values()
    data = [tuple(value.values()) for value in audit_values]
    log.info(data[0])
    insert_audit_table(audit_cols, data)


def convert_transient_tables(tables: dict[str, dict]):
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(f"use role {ROLE};")
        cursor.execute(f"use warehouse {WAREHOUSE};")
        tbl_cnt = 1
        total = len(list(tables.keys()))
        for table, audit_data in tables.items():
            try:
                log.info(f"Running table {tbl_cnt}/{total}: {table}")
                if audit_data["is_transient_before"] == "YES":
                    run_main_script(table, cursor)
                    tables[table]["status"] = "SUCCESS"
                else:
                    tables[table]["status"] = "SKIPPED"
                    log.info(f"{table} SKIPPED!")
                tbl_cnt += 1
            except Exception as e:
                log.error(f"{table} failed!!")
                tables[table]["status"] = "FAILED"
                tables[table]["error_msg"] = str(e)
                tbl_cnt += 1
                continue

        log.info(f"NUMBER OF TABLES PROCESSED: {len(list(tables.keys()))}")
        return tables


# def runner():
#     create_audit_table()
#     manifest = get_manifest()
#     # tables = get_all_snapshot_tables(manifest)
#     tables = {
#         **get_all_snapshot_tables(manifest),
#         **get_all_incremental_models(manifest),
#     }
#     tables = get_current_table_details(tables)
#     tables = convert_transient_tables(tables)
#     log.info("Prepare to load audit table..")
#     tables = get_current_table_details(tables)
#     tables = load_audit(tables)


if __name__ == "__main__":
    # runner()
    pass
