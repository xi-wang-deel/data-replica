import datetime
from airflow import DAG
from airflow.operators.bash_operator import BashOperator

# from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator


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

dag = DAG(
    dag_id="test_dbt_log_parser",
    schedule_interval=None,
    default_args=default_args,
    max_active_runs=1,
    catchup=False,
)

run_dbt_task = BashOperator(
    task_id='run_dbt',
    bash_command=f'dbt --use-experimental-parser build -s de_test {DBT_CONFIG}',
    dag=dag,
    on_failure_callback=send_dbt_failure_alert,
)
