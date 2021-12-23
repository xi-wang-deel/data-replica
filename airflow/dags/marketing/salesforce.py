import datetime
from airflow import DAG
from datetime import timedelta
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from slack_utils import(
    slack_alert,
    slack_miss_sla
)

'''
Stage data into Snowflake from Salesforce.
'''

salesforce_id ='fairer_aviation'

default_args = {
    'owner': 'Mat',
    'depends_on_past': False,
    'wait_for_downstream': False,
    'max_active_runs': 1,
    'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'start_date': datetime.datetime(2021, 8, 10),
    'sla': datetime.timedelta(minutes=50),
}

dag = DAG(
    dag_id='salesforce',
    default_args=default_args,
    schedule_interval="0 4-20/12 * * *",
    tags=["marketing", "fivetran"],
    description='Update raw database with fresh data from Salesforce',
    sla_miss_callback=slack_miss_sla,
    catchup=False
)

stage_salesforce = FivetranOperator(
    task_id='Stage_Salesforce',
    fivetran_conn_id='fivetran_conn',
    connector_id=salesforce_id,
    dag=dag
)

salesforce_sensor = FivetranSensor(
    task_id='Salesforce_Sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id=salesforce_id,
    poke_interval=5,
    dag=dag
)

stage_salesforce >> salesforce_sensor