import os
import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, download_latest_manifest
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack


default_args = {
    "owner": "Trevor",
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 8, 13),
    "email": ["trevor.pahigian@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_weekly
    schedule_interval="@weekly",
    tags=["weekly"],
    default_args=default_args,
    description="DAG for runs once a week",
    catchup=False,
    max_active_runs=1,
)

start_task = DummyOperator(task_id='start_task', dag=dag)
end_task = DummyOperator(task_id='end_task', dag=dag)

download_manifest = PythonOperator(
    dag=dag,
    task_id="download_manifest",
    provide_context=True,
    python_callable=download_latest_manifest,
)


dbt_build_weekly = BashOperator(
    dag=dag,
    task_id="dbt_build_weekly",
    bash_command=f"dbt --use-experimental-parser build -s tag:weekly {DBT_CONFIG}",
    on_failure_callback=slack.send_dbt_failure_alert,
)

project_evaluator_weekly = BashOperator(
    dag=dag,
    task_id="build_dbt_project_evaluator",
    bash_command=f"dbt --use-experimental-parser build -s package:dbt_project_evaluator {DBT_CONFIG}",
    on_failure_callback=slack.send_dbt_failure_alert,
)

interest_rates = SnowflakeOperator(
    dag=dag,
    task_id="load_exchange_rates",
    snowflake_conn_id="snowflake_load_conn",
    database=os.getenv("SNOWFLAKE_RAW_DB"),
    schema="api",
    sql=f"""
    CREATE OR REPLACE TABLE {os.getenv('SNOWFLAKE_RAW_DB')}.API.interest_rates
    as
    SELECT t.$1 as date, t.$2 as currency, t.$3 as credit_base_rate, t.$4 as debit_base_rate,
           current_timestamp as updated_at
    FROM @S3_STAGE/interest_rates (file_format => 'csv_skip_header', pattern=>'.*[.]CSV') t
    group by 1,2,3,4;
    """,
)

dbt_full_refresh_weekly = BashOperator(
    dag=dag,
    task_id="dbt_full_refresh_weekly",
    bash_command="dbt --use-experimental-parser build --full-refresh -s tag:weekly_full_refresh",
    on_failure_callback=slack.send_dbt_failure_alert,
)

start_task >> download_manifest >> [dbt_build_weekly, dbt_full_refresh_weekly] >> end_task
start_task >> [project_evaluator_weekly, interest_rates] >> end_task
