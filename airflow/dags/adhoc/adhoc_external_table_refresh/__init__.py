import os
from datetime import datetime
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.utils.airflow_utils import log, is_prod
from airflow.decorators import dag, task
from airflow.operators.python import get_current_context
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name


doc_string = """
### External tables Adhoc Dag
This Dag refreshes an external table.
All external tables live under the `RAW.EXTERNAL_TABLES` schema.

Parameters: table name.

**Note**: Only pass the `TABLE NAME`, not the fully qualified table name (i.e.: db.schema.table_name)
"""


default_args = {
    "owner": get_owner("data_platform"),
}


@dag(
    dag_id=get_current_folder_name(),  # adhoc_external_table_refresh
    schedule=None,
    start_date=datetime(2024, 5, 29),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    params={"table_name": ""},
    tags=["adhoc", "external tables"],
    description="Manually refreshes an external table in Snowflake.",
    doc_md=doc_string,
    default_args=default_args,
)
def main():
    @task
    def refresh_external_table():
        db = os.getenv("SNOWFLAKE_RAW_DB")
        table_name = get_current_context()["params"]["table_name"]
        log.info(f"Refreshing table {table_name}...")
        full_table_name = f"{db}.EXTERNAL_TABLES.{table_name}".upper()
        sql = f"alter external table {full_table_name} refresh;"
        role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
        warehouse = "LOADING" if is_prod() else "DEV"
        execute_query(
            sql,
            role=role,
            warehouse=warehouse,
            log=f"{full_table_name} successfully refreshed.",
        )

    refresh_external_table()


main()
