import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name


default_args = {
    "owner": "Anthony",
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 4, 13),
    "email": ["anthony@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_twice_a_day
    schedule_interval="0 */12 * * *",
    tags=["twice_a_day"],
    default_args=default_args,
    description="DAG for runs every 12 hours",
    catchup=False,
)

tags = "twice_a_day"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

dbt_build
