import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG


default_args = {
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 12, 19),
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="midnight",
    schedule_interval="0 3 * * *",
    tags=["daily"],
    default_args=default_args,
    description="Prepare data for integration with external tools",
    catchup=False,
)

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:daily {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

dbt_build
