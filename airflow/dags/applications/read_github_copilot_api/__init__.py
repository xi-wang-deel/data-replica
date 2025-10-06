from datetime import datetime, timedelta
import pandas as pd
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from applications.read_github_copilot_api.utils import (
    extract_data,
    transform_data,
    load_to_snowflake,
)
from deel_custom_packages.utils.slack_utils import slack
import logging

default_args = {
    "owner": get_owner("data_platform"),
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}

log = logging.getLogger("airflow.task")


@dag(
    dag_id="read_github_copilot_api",
    schedule="0 6 * * *",  # Run at 6 AM daily, after GitHub processes the previous day's data
    start_date=datetime(2025, 1, 1),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Loads GitHub Copilot metrics data to Snowflake",
    tags=["ingestion", "api", "github", "copilot"],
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
