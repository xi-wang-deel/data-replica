"""
#### Description
This DAG Loads invoice summary reports from S3 (s3://deel-data/data_report/) to Snowflake.
It is scheduled to run daily at 2:13 AM.

#### Parameters
* drop_table: Set to true to drop the table before creating it. Default: false
"""

import os
import logging
from datetime import datetime
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import dag_failure_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import execute_query

log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
}

ROLE = "LOADER" if os.getenv("AIRFLOW_ENV") == "prod" else "PLATFORM_DEVELOPER"
WAREHOUSE = "LOADING" if os.getenv("AIRFLOW_ENV") == "prod" else "DEV"
DB = os.getenv("SNOWFLAKE_RAW_DB")
SCHEMA = "DATA_REPORT_S3"
TABLE = "INVOICE_SUMMARY_REPORTS"


@dag(
    dag_id=get_current_folder_name(),  # read_invoice_summary_reports_s3
    schedule="13 2 * * *",
    start_date=datetime(2025, 4, 30),
    on_failure_callback=dag_failure_callback,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="This DAG Loads invoice summary reports",
    doc_md=__doc__,
    tags=["read", "s3", "invoice", "summary", "reports"],
    params={"drop_table": False},
)
def main():

    @task
    def start():
        log.info("Starting the DAG")
        return "DAG started"

    @task
    def end():
        log.info("Ending the DAG")
        return "DAG ended"

    @task
    def drop_table(params):
        drop = params["drop_table"]
        print(f"drop_table: {drop}")
        print(f"type: {type(drop)}")
        if drop:
            log.info("Dropping table in Snowflake")
            sql = f"DROP TABLE IF EXISTS {DB}.{SCHEMA}.{TABLE}"
            execute_query(query=sql, role=ROLE, warehouse=WAREHOUSE)
        else:
            log.info("Skipping table drop (drop_table=False)")

    @task
    def create_db_objects():
        log.info("Creating table in Snowflake")
        file_path = os.path.join(os.path.dirname(__file__), "utils", "create_objects.sql")
        with open(file_path, "r") as file:
            sql = file.read().format(db=DB, schema=SCHEMA, table_name=TABLE).split(";")
        execute_query(query=sql, role=ROLE, warehouse=WAREHOUSE)

    @task
    def load_data():
        log.info("Loading data from S3 to Snowflake")
        file_path = os.path.join(os.path.dirname(__file__), "utils", "load_data.sql")
        with open(file_path, "r") as file:
            sql = file.read().format(db=DB, schema=SCHEMA, table_name=TABLE)
            print(sql)
        execute_query(query=sql, role=ROLE, warehouse=WAREHOUSE)

    (
        start()
        >> drop_table()
        >> create_db_objects()
        >> load_data()
        >> end()
    )


main()
