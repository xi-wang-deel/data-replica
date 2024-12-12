import logging
from datetime import datetime, timedelta
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from data_classification.ingestion_classification import main
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name

log = logging.getLogger("airflow.task")

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2024, 12, 9),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 0,
    "retry_delay": timedelta(minutes=5),
    "concurrency": 1,
}


@dag(
    dag_id=get_current_folder_name(),  # ingestion_classification
    schedule_interval="*/15 * * * *" if is_prod() else None,
    user_defined_macros={
        "is_prod": is_prod,
    },
    description="Classify tables / columns in Snowflake RAW DB",
    catchup=False,
    max_active_runs=1,
    concurrency=1,
    default_args=default_args,
    doc_md="README.md",
    tags=["classification"],
)
def ingestion_classification():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting DAG run...")

    @task
    def run_classification():
        """
        Run the classification engine
        """
        log.info("Starting classification engine...")
        main.main()
        log.info("Classification engine completed.")

    @task(trigger_rule="all_done")
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("DAG run successfully.")

    start_task_obj = start_task()
    classification_task = run_classification()
    end_task_obj = end_task()

    (start_task_obj >> classification_task >> end_task_obj)


ingestion_classification()
