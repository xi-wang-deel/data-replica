from datetime import datetime, timedelta
from airflow import DAG
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.openreplay import OpenReplayOpperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, dbt_post_execution_callback
from deel_custom_packages.utils.airflow_utils import is_prod


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2022, 2, 7),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # read_openreplay_api
    schedule_interval="0 */12 * * *" if is_prod() else None,
    tags=["openreplay", "api", "dbt"],
    default_args=default_args,
    max_active_runs=1,
    description="Fetch openreplay session data and create data models",
    catchup=False,
)

extract = OpenReplayOpperator(task_id="fetch_endpoints", dag=dag)

load = SnowflakeOperator(
    task_id="stage_data",
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='fetch_endpoints') }}",
    dag=dag,
)

transform = DbtCoreOperator(
    dag=dag,
    task_id="dbt_build",
    dbt_command=f"dbt --use-experimental-parser build -s tag:openreplay_api {DBT_CONFIG}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)

extract >> load >> transform
