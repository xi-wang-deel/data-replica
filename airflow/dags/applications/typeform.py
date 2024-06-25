from datetime import datetime, timedelta
import os
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.operators.typeform import TypeformOpperator
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.airflow_utils import is_prod


default_args = {
    "depends_on_past": False,
    "start_date": datetime(2022, 8, 7),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")


def stage_data(ti):
    sql_query = ti.xcom_pull(task_ids="fetch_endpoints", key="return_value")
    sql_queries = sql_query.split(";")
    with snowflake_connection() as con:
        for q in sql_queries:
            con.cursor().execute(q)


dag = DAG(
    dag_id="read_typeform_api",
    schedule_interval="0 */3 * * *" if is_prod() else None,
    tags=["typeform", "api", "dbt"],
    default_args=default_args,
    description="Fetch typeform data and create data models",
    max_active_runs=1,
    catchup=False,
)

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:typeform {DBT_CONFIG}",
    on_failure_callback=slack.send_dbt_failure_alert,
)

api_task = TypeformOpperator(task_id="fetch_endpoints", dag=dag)

stage_task = SnowflakeOperator(
    task_id="stage_data",
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='fetch_endpoints') }}",
    dag=dag,
)

api_task >> stage_task >> dbt_build
