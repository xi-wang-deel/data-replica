from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from vitally import VitallyOpperator
from sql_test import SQLTestOperator
from slack_utils import slack_alert
from dbt_utils import DBT_CONFIG


default_args = {
    'depends_on_past': False,
    'start_date': datetime(2021, 9, 21),
    'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': timedelta(minutes=1),
}

dag = DAG(
    dag_id='read_vitally_api',
    schedule_interval='*/30 * * * *',
    tags=['vitally', 'api', 'dbt'],
    default_args=default_args,
    max_active_runs = 1,
    description='Fetch Vitall data and create data models',
    catchup=False,
)

extract = VitallyOpperator(
    task_id='fetch_endpoints',
    dag=dag
)

load = SnowflakeOperator(
    task_id='stage_data', 
    snowflake_conn_id='snowflake_load_conn', 
    sql="{{ task_instance.xcom_pull(task_ids='fetch_endpoints') }}",
    dag=dag
)

transform = BashOperator(
    dag=dag,
    task_id='dbt_build',
    bash_command=f'dbt --use-experimental-parser --no-write-json build -s tag:vitally_api {DBT_CONFIG}'
)

# alter = SQLTestOperator(
#     dag=dag,
#     task_id='termination_alert',
#     slack_conn='slack_termination_notes',
#     test_folders='vitally',
#     message_type='text',
#     msg_header='New termination found',
# )

extract >> load >> transform
