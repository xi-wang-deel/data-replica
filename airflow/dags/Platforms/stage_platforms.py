import airflow
import datetime
from airflow import DAG
from datetime import timedelta
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

'''
Stage data into Snowflake from paid platforms.
'''

google_ads_id = 'grease_jealous'
linkedin_id = 'sandworm_swab'

default_args = {
    'owner': 'Mat',
    'depends_on_past': False,
    # 'email': ['airflow@example.com'],
    # 'email_on_failure': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'start_date': datetime.datetime(2021, 8, 10)
}

dag = DAG(
    dag_id='Stage_Paid_Platforms',
    default_args=default_args,
    schedule_interval='@daily',
    description='Stage paid platform data from Fivetran to Snowflake',
)

stage_google_ads = FivetranOperator(
    task_id='Stage_Google_Ads',
    fivetran_conn_id='fivetran_conn',
    connector_id=google_ads_id,
    dag=dag
)

google_ads_sensor = FivetranSensor(
    task_id='Google_Ads_Sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id=google_ads_id,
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

stage_google_ads >> google_ads_sensor
stage_linkedin >> linkedin_sensor
