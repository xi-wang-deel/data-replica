import datetime
from airflow import DAG
from datetime import timedelta
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor
from airflow.operators.dummy import DummyOperator

from sql_test import SQLTestOperator
from dbt_utils import DbtTaskGenerator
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
    'start_date': datetime.datetime(2021, 8, 10),
    'max_active_runs': 1,
    'sla': datetime.timedelta(minutes=50),
}

fivetran_ids = {
    'salesforce': 'fairer_aviation',
    'google': 'subdivision_configuration',
    'linkedin': 'sandworm_swab',
    'facebook': 'accompaniment_reversible',
    'bing': 'unsoiled_luckily',
    # 'twitter': 'helper_humorous',
    'hubspot': 'wildcard_worshipping'
}

dbt_tags = list(fivetran_ids.keys()) + ['attribution_model']

dag = DAG(
    dag_id='attribution_model',
    default_args=default_args,
    schedule_interval='0 4-20/12 * * *',
    tags=['sales', 'fivetran', 'dbt'],
    description='Load and transform sales data',
    sla_miss_callback=slack_miss_sla,
    catchup=False
)

sales_transformations = DbtTaskGenerator(
    dag=dag,
    tag=dbt_tags
)

upstream = {
    'attribution_model': DummyOperator(dag=dag, task_id='heap_dummy')
}

for source, conn_id in fivetran_ids.items():
    opt = FivetranOperator(
        task_id=f'call_{source}',
        fivetran_conn_id='fivetran_conn',
        connector_id=conn_id,
        dag=dag
    ) 
    snr = FivetranSensor(
        task_id=f'{source}_sensor',
        fivetran_conn_id='fivetran_conn',
        connector_id=conn_id,
        poke_interval=5,
        dag=dag
    )
    opt >> snr
    upstream.setdefault(source, []).append(snr)

attribution_tests = SQLTestOperator(
    dag=dag, 
    task_id='attribution_tests',
    test_folders='attribution'
)

sales_transformations.map_tasks(
    upstream=upstream,
    downstream=attribution_tests
)