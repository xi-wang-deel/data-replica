from datetime import datetime, timedelta
import pandas as pd
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from applications.read_cursor_api.utils import (
    extract_data,
    transform_data,
    load_to_snowflake,
)
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.slack_utils import slack
import os
import logging

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = "LOADING" if is_prod() else "DEV"
schema = "API"
table_name = "CURSOR_API_DAILY_USAGE"

default_args = {
    "owner": get_owner("data_platform"),
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}

log = logging.getLogger("airflow.task")


@dag(
    dag_id="read_cursor_api",
    schedule="0 5 * * *",
    start_date=datetime(2025, 9, 1),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Loads data from Cursor API to Snowflake",
    tags=["ingestion", "api", "cursor"],
)
def main():
    @task
    def extract_task(**context):
        log.info("Starting extract_data task")
        return extract_data(**context)

    @task
    def transform_task(records: list) -> pd.DataFrame:
        log.info("Starting transform_data task")
        return transform_data(records)

    @task
    def load_task(data: pd.DataFrame):
        log.info("Starting load_to_snowflake task")
        load_to_snowflake(data)

    data = extract_task()
    transformed_data = transform_task(data)
    load_task(transformed_data)
    log.info("DAG completed successfully")


main()
