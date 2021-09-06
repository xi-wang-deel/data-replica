import airflow
import datetime
from airflow import DAG
from datetime import timedelta
from airflow.models import Variable
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor
from airflow.operators.bash import BashOperator
from slack_utils import slack_alert

'''
Stage data into Snowflake from paid platforms.
'''
DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'

google_id = 'grease_jealous'
linkedin_id = 'sandworm_swab'
facebook_id = 'accompaniment_reversible'
salesforce_id ='fairer_aviation'
bing_id = 'unsoiled_luckily'
# heap_id = 'balm_helplessness'

default_args = {
    'owner': 'Mat',
    'depends_on_past': False,
    'email': ['mateusz@letsdeel.com'],
    'email_on_failure': True,
    'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'start_date': datetime.datetime(2021, 8, 10)
}

dag = DAG(
    dag_id='attribution_model',
    default_args=default_args,
    schedule_interval="0 */4 * * *",
    tags=["marketing", "raw", "dbt"],
    description='Update source data for attribution and transform it in dbt'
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

dbt_run_attribution = BashOperator(
    task_id='dbt_run_attribution',
    bash_command=f'dbt run --models tag:attribution_model {DBT_CONFIG}',
    dag=dag
)

dbt_schema_test_attribution = BashOperator(
    task_id='dbt_schema_test_attribution',
    bash_command=f'dbt test --models tag:attribution_model {DBT_CONFIG}',
    dag=dag
)

dbt_data_test_attribution = BashOperator(
    task_id='dbt_data_test_attribution',
    bash_command=f'dbt test --data --models tag:attribution_model {DBT_CONFIG}',
    dag=dag
)

stage_google >> google_sensor
stage_linkedin >> linkedin_sensor
stage_facebook >> facebook_sensor
stage_salesforce >> salesforce_sensor
stage_bing >> bing_sensor
[google_sensor,linkedin_sensor,facebook_sensor,salesforce_sensor,bing_sensor] >> dbt_run_attribution
[dbt_run_attribution] >> dbt_schema_test_attribution
[dbt_schema_test_attribution] >> dbt_data_test_attribution
