import airflow
import datetime
from airflow import DAG
from datetime import timedelta
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

'''
Stage data into Snowflake from paid platforms.
'''

google_id = 'grease_jealous'
linkedin_id = 'sandworm_swab'
facebook_id = 'accompaniment_reversible'
salesforce_id ='fairer_aviation'
##heap_id = 'ont_easier'

default_args = {
    'owner': 'Mat',
    'depends_on_past': False,
    'email': ['mateusz@letsdeel.com'],
    'email_on_failure': True,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'start_date': datetime.datetime(2021, 8, 10)
}

dag = DAG(
    dag_id='Attribution_all_sources',
    default_args=default_args,
    schedule_interval='@daily',
    description='Update source data for attribution (facebook, linkedin, google, salesforce, heap',
)

stage_google = FivetranOperator(
    task_id='Stage_Google',
    fivetran_conn_id='fivetran_conn',
    connector_id=google_id,
    dag=dag
)

google_sensor = FivetranSensor(
    task_id='Google_Sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id=google_id,
    poke_interval=5,
    dag=dag
)

stage_linkedin = FivetranOperator(
    task_id='Stage_Linkedin',
    fivetran_conn_id='fivetran_conn',
    connector_id=linkedin_id,
    dag=dag
)

linkedin_sensor = FivetranSensor(
    task_id='Linkedin_Sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id=linkedin_id,
    poke_interval=5,
    dag=dag
)

stage_facebook = FivetranOperator(
    task_id='Stage_Facebook',
    fivetran_conn_id='fivetran_conn',
    connector_id=facebook_id,
    dag=dag
)

facebook_sensor = FivetranSensor(
    task_id='Facebook_Sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id=facebook_id,
    poke_interval=5,
    dag=dag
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

# stage_heap = FivetranOperator(
#     task_id='Stage_Heap',
#     fivetran_conn_id='fivetran_conn',
#     connector_id=heap_id,
#     dag=dag
# )
#
# heap_sensor = FivetranSensor(
#     task_id='Heap_Sensor',
#     fivetran_conn_id='fivetran_conn',
#     connector_id=heap_id,
#     poke_interval=5,
#     dag=dag
# )

stage_google >> google_sensor
stage_linkedin >> linkedin_sensor
stage_facebook >> facebook_sensor
stage_salesforce >> salesforce_sensor
#stage_heap >> heap_sensor

