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
    dag_id='sales_transformations',
    default_args=default_args,
    schedule_interval="0 4-20/12 * * *",
    tags=["sales", "dbt"],
    description='Transformations of sales sources',
    catchup=False
)

wait_for_salesforce = ExternalTaskSensor(
    dag=dag,
    task_id='wait_for_salesforce',
    external_dag_id='salesforce',
    timeout=60*50,
)

sales_transformations = DbtTaskGenerator(
    dag=dag,
    tag='salesforce'
)

sales_transformations.map_tasks(upstream=wait_for_salesforce)