import datetime
from airflow import DAG
from datetime import timedelta
from airflow.sensors.external_task import ExternalTaskSensor

from slack_utils import slack_alert
from dbt_utils import DbtTaskGenerator



default_args = {
    'owner': 'Mat',
    'depends_on_past': False,
    # 'email': ['mateusz@letsdeel.com'],
    # 'email_on_failure': True,
    'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'start_date': datetime.datetime(2021, 8, 10)
}

dag = DAG(
    dag_id='attribution_model',
    default_args=default_args,
    schedule_interval="0 4-20/12 * * *",
    tags=["marketing", "dbt"],
    description='Complete attribution_model transformation pipeline',
    catchup=False
)

wait_for_paid_platforms = ExternalTaskSensor(
    dag=dag,
    task_id='wait_for_paid_platforms',
    external_dag_id='paid_platforms',
    timeout=60*50,
)

wait_for_salesforce = ExternalTaskSensor(
    dag=dag,
    task_id='wait_for_salesforce',
    external_dag_id='salesforce',
    timeout=60*50,
)

attribution_model = DbtTaskGenerator(
    dag=dag,
    tag='attribution_model'
)

attribution_model.map_tasks(upstream=wait_for_salesforce >> wait_for_paid_platforms)