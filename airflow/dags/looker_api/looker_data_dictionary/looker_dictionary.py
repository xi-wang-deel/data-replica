from datetime import datetime, timedelta
from airflow.decorators import dag, task
from deel_custom_packages.utils.slack_utils import slack_alert
from looker_api.looker_data_dictionary.utils.looker_dictionary_utils import execute

default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2024, 2, 28),
    "on_failure_callback": slack_alert,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}


@dag(
    schedule="45 2 * * *",
    dag_id="looker_data_dictionary",
    max_active_runs=1,
    catchup=False,
    tags=["looker", "api", "data dictionary"],
    default_args=default_args,
    description="Gets All Looker Models and explores to build Looker's data dictionary.",
)
def looker_data_dictionary():

    @task
    def run_etl(**context):
        execute()

    run_etl()


looker_data_dictionary()
