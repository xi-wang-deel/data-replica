import datetime
from airflow import DAG
from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert
from airflow.sensors.external_task import ExternalTaskSensor


default_args = {
    'owner':'Anthony',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 9, 20),
    "email": ["anthony@letsdeel.com"],
    "email_on_failure": False,
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id="transform_deel_databases",
    schedule_interval="0 */1 * * *",
    tags=["transform", "deel_platform"],
    default_args=default_args,
    description='Transform tables from deel databases',
    catchup=False,
)

wait_for_raw_load = ExternalTaskSensor(
    dag=dag,
    task_id='wait_for_raw_load',
    external_dag_id='elt_deel_databases',
    timeout=60*50,
)

transform_tasks = DbtTaskGenerator(
    dag=dag,
    tag='transform'
)

transform_tasks.map_tasks(upstream=wait_for_raw_load)
