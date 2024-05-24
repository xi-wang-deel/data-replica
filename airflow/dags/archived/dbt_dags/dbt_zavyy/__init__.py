import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert


default_args = {
    "owner": "Trevor",
    "depends_on_past": False,
    "start_date": datetime.datetime(2024, 1, 16),
    "email": ["trevor.pahigian@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_zavyy
    schedule_interval="0 5 * * *",
    tags=["zavyy", "daily"],
    default_args=default_args,
    description="DAG for Zavyy models, runs once a day at 5 am UTC",
    catchup=False,
)

dbt_build_zavyy = BashOperator(
    dag=dag,
    task_id="dbt_build_zavyy",
    bash_command="dbt --use-experimental-parser build -s tag:zavyy",
    on_failure_callback=send_dbt_failure_alert,
)
