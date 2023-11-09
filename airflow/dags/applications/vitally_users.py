from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from deel_custom_packages.operators.vitally_users import VitallyUsersOpperator
from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG


default_args = {
    "depends_on_past": False,
    "start_date": datetime(2021, 9, 21),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id="read_vitally_users_api",
    schedule_interval="0 */2 * * *",
    tags=["vitally", "api", "dbt"],
    default_args=default_args,
    max_active_runs=1,
    description="Fetch Vitall data and create data models",
    catchup=False,
)

extract = VitallyUsersOpperator(task_id="fetch_endpoints", dag=dag)

load = SnowflakeOperator(
    task_id="stage_data",
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='fetch_endpoints') }}",
    dag=dag,
)

transform = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:vitally_users_api {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

extract >> load >> transform
