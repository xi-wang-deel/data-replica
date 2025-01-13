from datetime import datetime, timedelta
import os
from airflow import DAG
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.operators.stripe import StripeOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, dbt_post_execution_callback
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2023, 4, 7),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")


def stage_data(ti):
    sql_query = ti.xcom_pull(task_ids="fetch_endpoints", key="return_value")
    sql_queries = sql_query.split(";")
    execute_query(query=sql_queries)


dag = DAG(
    dag_id=get_current_folder_name(),  # read_stripe_api
    schedule_interval="0 */3 * * *" if is_prod() else None,
    tags=["stripe", "api", "dbt"],
    default_args=default_args,
    description="Fetch stripe data and create data models",
    max_active_runs=1,
    catchup=False,
)

dbt_build = DbtCoreOperator(
    dag=dag,
    task_id="dbt_build",
    dbt_command=f"dbt --use-experimental-parser build -s tag:stripe_api {DBT_CONFIG}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)

api_task = StripeOperator(task_id="fetch_endpoints", dag=dag)

stage_task = SnowflakeOperator(
    task_id="stage_data",
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='fetch_endpoints') }}",
    dag=dag,
)

api_task >> stage_task >> dbt_build
