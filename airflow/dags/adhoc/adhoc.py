import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    'owner':'Anthony',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 9, 9),
    'on_failure_callback': slack_alert 
}

dag = DAG(
    dag_id='adhoc',
    schedule_interval=None,
    tags=["manual", "adhoc"],
    default_args=default_args,
    description='Adhoc dag loads, manual executions only',
    catchup=False,
)

BashOperator(
    dag=dag,
    task_id='adhoc_batch',
    bash_command="{{ dag_run.conf.get('bash_command', '') }}"
)

adhoc_tasks = DbtTaskGenerator(
    dag=dag,
    tag='adhoc'
)

adhoc_tasks.map_tasks()
