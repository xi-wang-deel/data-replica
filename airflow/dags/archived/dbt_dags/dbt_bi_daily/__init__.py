import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG


default_args = {
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 8, 11),
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_bi_daily,
    schedule_interval="0 */12 * * *",
    tags=["bi_daily"],
    default_args=default_args,
    description="Runs models twice per day at 1200 UTC and 0000 UTC",
    catchup=False,
)

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:bi_daily {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

dbt_build
