import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG

default_args = {
    "owner": "Bilal",
    "depends_on_past": False,
    "start_date": datetime.datetime(2022, 7, 17),
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_ns_looker_diff_weekly
    schedule_interval="0 0 * * 1",
    tags=["Weekly", "DBT"],
    default_args=default_args,
    description="Ingest rev difference for netsuite with looker",
    catchup=False,
)


tags = "weekly_ns_looker_diff"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

dbt_build
