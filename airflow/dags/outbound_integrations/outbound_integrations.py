import datetime
from airflow import DAG
from airflow.sensors.external_task import ExternalTaskSensor

from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    'owner':'Piotr',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 12, 19),
    "email": ["piotr@letsdeel.com"],
    "email_on_failure": False,
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id="outbound_integrations",
    schedule_interval="* 03 * * *",
    tags=["outbound"],
    default_args=default_args,
    description='Prepare data for integration with external tools',
    catchup=False,
)

wait_for_revenue = ExternalTaskSensor(
    dag=dag,
    task_id='wait_for_revenue',
    external_dag_id='revenue',
    timeout=60*50,
)

integration_tasks = DbtTaskGenerator(
    dag=dag,
    tag='vitally'
)

integration_tasks.map_tasks(upstream=wait_for_revenue)
