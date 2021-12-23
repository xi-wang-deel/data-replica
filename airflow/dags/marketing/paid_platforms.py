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
Stage data into Snowflake from paid platforms.
'''

google_id = 'grease_jealous'
linkedin_id = 'sandworm_swab'
facebook_id = 'accompaniment_reversible'
salesforce_id = 'fairer_aviation'
bing_id = 'unsoiled_luckily'
twitter_id = 'helper_humorous'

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
    dag_id='paid_platforms',
    default_args=default_args,
    schedule_interval="0 4-20/12 * * *",
    tags=["marketing", "fivetran"],
    description='Update raw database with fresh data regarding ad platforms and campaign performance',
    sla_miss_callback=slack_miss_sla,
    catchup=False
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

stage_bing = FivetranOperator(
    task_id='Stage_Bing',
    fivetran_conn_id='fivetran_conn',
    connector_id=bing_id,
    dag=dag
)

bing_sensor = FivetranSensor(
    task_id='Bing_Sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id=bing_id,
    poke_interval=5,
    dag=dag
)

stage_twitter = FivetranOperator(
    task_id='Stage_Twitter',
    fivetran_conn_id='fivetran_conn',
    connector_id=twitter_id,
    dag=dag
)

twitter_sensor = FivetranSensor(
    task_id='Twitter_Sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id=twitter_id,
    poke_interval=5,
    dag=dag
)

stage_google >> google_sensor
stage_linkedin >> linkedin_sensor
stage_facebook >> facebook_sensor
stage_bing >> bing_sensor
stage_twitter >> twitter_sensor
