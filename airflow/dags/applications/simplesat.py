from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from simplesat import SimplesatApiOperator
from slack_utils import slack_alert
from dbt_utils import DBT_CONFIG

default_args = {
    "depends_on_past": False,
    "start_date": datetime(2022, 7, 21),
    "on_failure_callback": slack_alert,
    "retries": 2,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id="read_simplesat_api",
    schedule_interval="0 */4 * * *",
    tags=["simplesat", "api", "dbt"],
    default_args=default_args,
    description="Fetch simplesat data and create data models",
    max_active_runs=1,
    catchup=False,
)

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
    f"--no-write-json build -s tag:simplesat {DBT_CONFIG}",
)

api_task = SimplesatApiOperator(task_id="fetch_endpoints", dag=dag)

load = SnowflakeOperator(
    task_id="stage_data",
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='fetch_endpoints') }}",
    dag=dag,
)

api_task >> load >> dbt_build
