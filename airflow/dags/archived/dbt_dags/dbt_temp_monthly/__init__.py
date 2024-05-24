import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert


default_args = {
    "owner": "Leo Henriques",
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 12, 1),
    "email": ["leonardo.henriques@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_temp_monthly
    schedule_interval="0 6 1 * *",
    tags=["monthly"],
    default_args=default_args,
    description="Temporary dag created for ML. Will be dropped in the near future. DO NOT ADD ANY TASKS!",
    catchup=False,
)

dbt_build_quarterly = BashOperator(
    dag=dag,
    task_id="dbt_build_monthly",
    bash_command=f"dbt --use-experimental-parser build -s tag:temp_monthly {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)
