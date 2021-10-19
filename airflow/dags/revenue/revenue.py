import datetime
from airflow import DAG
from airflow.sensors.external_task import ExternalTaskSensor

from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    'owner':'Piotr',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 8, 11),
    "email": ["piotr@letsdeel.com"],
    "email_on_failure": False,
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id="revenue",
    schedule_interval="0 */1 * * *",
    tags=["analytics", "deel_platform"],
    default_args=default_args,
    description='Generate, test and store different revenue streams',
    catchup=False,
)

wait_raw_load = ExternalTaskSensor(
    dag=dag,
    task_id='wait_raw_load',
    external_dag_id='elt_deel_databases',
    external_task_id='finish_sapshots',
    timeout=60*50,
)

revenue_tasks = DbtTaskGenerator(
    dag=dag,
    tag='revenue'
)

revenue_tasks.map_tasks(upstream=wait_raw_load)
