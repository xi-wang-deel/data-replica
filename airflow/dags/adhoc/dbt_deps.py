import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

from dbt_utils import DBT_CONFIG
from slack_utils import slack_alert


default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 9, 27),
    'on_failure_callback': slack_alert,
}

dag = DAG(
    'dbt_deps',
    schedule_interval=None,
    tags=['dbt', 'adhoc'],
    default_args=default_args,
    description='Installs dbt dependencies',
    catchup=False,
)

dbt_deps = BashOperator(
    task_id='install_dbt_deps',
    bash_command=f'dbt deps {DBT_CONFIG}',
    dag=dag
)