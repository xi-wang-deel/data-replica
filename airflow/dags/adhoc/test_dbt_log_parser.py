import datetime
from airflow import DAG
from airflow.operators.python import PythonOperator

# from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator


from deel_custom_packages.utils.airflow_utils import exe_cmd
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    send_dbt_failure_alert,
)


default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2021, 8, 11),
    "on_failure_callback": slack_alert,
    "retries": 0,
    "retry_delay": datetime.timedelta(minutes=1),
    "sla": datetime.timedelta(minutes=120),
}


def build_dbt_models(**context):
    command = f"dbt --use-experimental-parser build -s de_test {DBT_CONFIG} "
    exe_cmd(command)


dag = DAG(
    dag_id="test_dbt_log_parser",
    schedule_interval=None,
    default_args=default_args,
    max_active_runs=1,
    catchup=False,
)


dbt_build = PythonOperator(
    dag=dag,
    task_id="dbt_build",
    python_callable=build_dbt_models,
    provide_context=True,
    on_failure_callback=send_dbt_failure_alert,
)
