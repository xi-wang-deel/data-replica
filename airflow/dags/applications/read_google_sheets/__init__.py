from datetime import datetime
from airflow.decorators import dag, task
from airflow.operators.python import get_current_context
from applications.read_google_sheets.utils import (
    dag_default_args,
    Schedules,
    ingest_google_sheet,
    ingestion_configs,
    cleanup_tables,
)
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.slack_utils import slack
import logging


for schedule in Schedules:
    dag_id = f"read_google_sheets_{schedule.name}".lower()

    @dag(
        dag_id=dag_id,
        default_args=dag_default_args,
        max_active_runs=1,
        start_date=datetime(2025, 4, 10),
        tags=["gsheet_ingestion", "dynamic"],
        schedule_interval=schedule.value if is_prod() else None,
        on_failure_callback=slack.send_dag_failure_alert,
        catchup=False,
        doc_md=__doc__
    )
    def main():

        @task
        def start_task():
            logging.info("Starting google sheet ingestion workflow")

        @task
        def get_configs(dag_schedule: str):
            schedule_configs = [
                config for config in ingestion_configs if config["schedule"] == dag_schedule and config["enabled"]
            ]
            return schedule_configs

        @task(
            map_index_template="{{ table_name }}",
            retries=1,
            retry_delay=300,
            on_failure_callback=slack.send_gsheet_ingestion_failure_alert,
        )
        def load_gsheet_to_snowflake(**kwargs):
            config = kwargs["config"]
            context = get_current_context()
            table_name = config["table_name"].replace(" ", "_").lower()
            owner = config["owner"]
            context["table_name"] = table_name
            context["owner"] = owner
            ingest_google_sheet(**config)

        @task
        def cleanup_stale_tables(configs: list):
            cleanup_tables(configs=configs)

        @task
        def end_task():
            logging.info("Finishing google sheet ingestion workflow.")

        start = start_task()
        config = get_configs(dag_schedule=schedule.value)
        ops = load_gsheet_to_snowflake.expand(config=config)
        cleanup = cleanup_stale_tables(configs=ingestion_configs)
        end = end_task()

        start >> config >> ops >> cleanup >> end

    main()
