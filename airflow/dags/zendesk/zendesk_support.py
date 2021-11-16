import datetime
from airflow import DAG
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


zendesk_id ='peach_dispatched'

default_args = {
    'owner':'Javi',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 9, 21),
    'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': datetime.timedelta(minutes=1.5),
}

dag = DAG(
    dag_id="zendesk_refresh",
    schedule_interval="*/10 * * * *",
    tags=[ "zendesk","dbt","fivetran"],
    default_args=default_args,
    description='Generate, test and store zendesk support tickets',
    catchup=False,
)

stage_zendesk = FivetranOperator(
    task_id='stage_zendesk',
    fivetran_conn_id='fivetran_conn',
    connector_id=zendesk_id,
    dag=dag
)

zendesk_sensor = FivetranSensor(
    task_id='zendesk_sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id=zendesk_id,
    poke_interval=5,
    dag=dag
)

zendesk_tasks = DbtTaskGenerator(
    dag=dag,
    tag='zendesk_support'
)

stage_zendesk >> zendesk_sensor
zendesk_tasks.map_tasks(upstream=zendesk_sensor)