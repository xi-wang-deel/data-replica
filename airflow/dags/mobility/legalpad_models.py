import datetime
from airflow import DAG
from datetime import timedelta
from fivetran_provider.operators.fivetran import FivetranOperator
from airflow.operators.bash import BashOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from sql_test import SQLTestOperator
from dbt_utils import DBT_CONFIG
from slack_utils import(
    slack_alert,
    slack_miss_sla
)

default_args = {
    'owner': 'Mat',
    'depends_on_past': False,
    'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'start_date': datetime.datetime(2022, 12, 5),
    'max_active_runs': 1,
    'sla': datetime.timedelta(minutes=50),
}

fivetran_ids = {
    'salesforce_lp': 'unframed_conformity',
    'google_analytics_lp': 'funny_anthropologists',
    'product_postgres_lp': 'sierra_valiant',
    'hubspot_lp': 'infidelity_causeway',
}


dag = DAG(
    dag_id='legalpad_models',
    default_args=default_args,
    schedule_interval='0 0 * * *',
    tags=['legalpad', 'fivetran', 'dbt'],
    description='Load and transform Legalpad data',
    sla_miss_callback=slack_miss_sla,
    catchup=False
)

# legalpad_tests = SQLTestOperator(
#     dag=dag,
#     task_id='legalpad_tests',
#     test_folders='legalpad' 
#                  """Need to add tests sub-directory?"""
# )

dbt_build_legalpad = BashOperator(
        dag=dag,
        task_id='dbt_build_legalpad',
        bash_command=f'dbt --use-experimental-parser --no-write-json build -s tag:legalpad {DBT_CONFIG}'
    )

for source, conn_id in fivetran_ids.items():
    opt = FivetranOperator(
        task_id=f'call_{source}',
        fivetran_conn_id='fivetran_conn',
        connector_id=conn_id,
        execution_timeout=timedelta(minutes=90),
        dag=dag
    )
    snr = FivetranSensor(
        task_id=f'{source}_sensor',
        fivetran_conn_id='fivetran_conn',
        execution_timeout=timedelta(minutes=240),
        connector_id=conn_id,
        poke_interval=5,
        dag=dag
    )
    dbt_build = BashOperator(
        dag=dag,
        task_id=f'{source}_dbt_build',
        execution_timeout=timedelta(minutes=90),
        bash_command=f'dbt --use-experimental-parser --no-write-json build -s tag:{source} {DBT_CONFIG}'
    )
    opt >> snr >> dbt_build >> dbt_build_legalpad

# dbt_build_legalpad >> legalpad_tests
