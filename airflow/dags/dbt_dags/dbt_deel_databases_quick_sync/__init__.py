import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator


from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack_alert, slack_miss_sla

default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2021, 8, 11),
    "on_failure_callback": slack_alert,
    "retries": 0,
    "retry_delay": datetime.timedelta(minutes=1),
    "sla": datetime.timedelta(minutes=120),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_deel_databases_quick_sync
    schedule_interval="*/30 * * * *",
    tags=["raw", "fivetran", "deel_quick_sync"],
    default_args=default_args,
    description="Extract and load from deel databases quicksync tables",
    sla_miss_callback=slack_miss_sla,
    max_active_runs=1,
    catchup=False,
)

tags = "quicksync"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser --no-write-json build -s tag:{tags} {DBT_CONFIG}",
)
