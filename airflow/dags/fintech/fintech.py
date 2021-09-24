import datetime
from airflow import DAG
from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert
from airflow.sensors.external_task import ExternalTaskSensor


default_args = {
    'owner':'Anthony',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 9, 22),
    "email": ["anthony@letsdeel.com"],
    "email_on_failure": False,
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id='fintech',
    schedule_interval="0 */1 * * *",
    tags=["analytics", "operations"],
    default_args=default_args,
    description='Generate, test and store different fintech metrics',
    catchup=False,
)

wait_for_transform = ExternalTaskSensor(
    dag=dag,
    task_id='wait_for_transform',
    external_dag_id='transform_deel_databases',
    timeout=60*50,
)

fintech_tasks = DbtTaskGenerator(
    dag=dag,
    tag='fintech'
)

fintech_tasks.map_tasks(upstream=wait_for_transform)
