import datetime
from airflow import DAG
from deel_custom_packages.operators.dbt import DbtCoreOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import dbt_post_execution_callback


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2023, 2, 28),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_snowflake_monitoring
    schedule_interval="0 1 * * *",
    tags=["monitoring"],
    default_args=default_args,
    description="Runs dbt_snowflake_monitoring package models",
    max_active_runs=1,
    catchup=False,
)

dbt_build = DbtCoreOperator(
    dag=dag,
    task_id="build_dbt_snowflake_monitoring",
    dbt_command=f"dbt --use-experimental-parser build -s package:dbt_snowflake_monitoring {DBT_CONFIG}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)
