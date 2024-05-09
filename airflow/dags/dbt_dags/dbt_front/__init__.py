import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert


default_args = {
    "owner": "Javier Gamboa",
    "depends_on_past": False,
    "start_date": datetime.datetime(2024, 2, 20),
    "email": ["javier.gamboa@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_front
    schedule_interval="0 5 * * *",
    tags=["front", "daily"],
    default_args=default_args,
    description="DAG for Front models, runs once a day at 5 am UTC",
    catchup=False,
)

dbt_build_front = BashOperator(
    dag=dag,
    task_id="dbt_build_front",
    bash_command="dbt --use-experimental-parser build -s tag:front",
    on_failure_callback=send_dbt_failure_alert,
)
