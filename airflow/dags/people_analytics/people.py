import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG

DBT_TARGET = "people_analytics"

default_args = {
    "depends_on_past": False,
    "start_date": datetime.datetime(2024, 1, 8),
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="people_analytics",
    schedule_interval="0 */12 * * *",
    tags=["people"],
    default_args=default_args,
    description="Runs models with People tag every 12 hours. This is for Deel People team internal HR analytics.",
    catchup=False,
)

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:people --target {DBT_TARGET} {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

dbt_build
