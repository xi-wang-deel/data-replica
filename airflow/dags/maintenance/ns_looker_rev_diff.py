import datetime
from airflow import DAG
from datetime import timedelta
from airflow.utils.task_group import TaskGroup
from airflow.operators.bash import BashOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from slack_utils import slack_alert
from dbt_utils import DBT_CONFIG

default_args = {
    'owner':'Bilal',
    'depends_on_past': False,
    'start_date': datetime.datetime(2022, 7, 17),
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id='ns_looker_diff_weekly',
    schedule_interval='0 0 * * 1',
    tags=['Weekly','DBT'],
    default_args=default_args,
    description='Ingest rev difference for netsuite with looker',
    catchup=False,
)


tags = 'weekly_ns_looker_diff'

dbt_build = BashOperator(
    dag=dag,
    task_id='dbt_build',
    bash_command=f'dbt --use-experimental-parser --no-write-json build -s tag:{tags} {DBT_CONFIG}'
)

dbt_build
