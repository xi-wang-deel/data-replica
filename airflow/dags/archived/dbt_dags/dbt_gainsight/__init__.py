import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert


default_args = {
    "owner": "Trevor",
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 9, 1),
    "email": ["trevor.pahigian@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_gainsight
    schedule_interval="0 * * * *",
    tags=["gainsight", "hourly"],
    default_args=default_args,
    description="DAG for Gainsight models, runs once a hour",
    catchup=False,
)

dbt_build_gainsight = BashOperator(
    dag=dag,
    task_id="dbt_build_gainsight",
    bash_command=f"dbt --use-experimental-parser build -s tag:gainsight {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)
