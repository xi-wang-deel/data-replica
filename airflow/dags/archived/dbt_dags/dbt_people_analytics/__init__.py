import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG

DBT_TARGET = "people_analytics"

default_args = {
    "depends_on_past": False,
    "start_date": datetime.datetime(2024, 1, 8),
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_people_analytics
    schedule_interval=(
        "30 */3 * * 1-5"
        if datetime.datetime.utcnow().isoweekday() not in (6, 7)
        else "30 */5 * * 6-7"
    ),
    tags=["people"],
    default_args=default_args,
    description="Runs models with People tag 1.5 hour after production database sync is triggered. \
                This is for Deel People team internal HR analytics.",
    catchup=False,
)

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:people {DBT_CONFIG}",
    on_failure_callback=slack.send_dbt_failure_alert,
)

dbt_build
