import datetime
from airflow import DAG

from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 12, 19),
    'email_on_failure': False,
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id='midnight',
    schedule_interval='0 3 * * *',
    tags=['vitally', 'heap'],
    default_args=default_args,
    description='Prepare data for integration with external tools',
    catchup=False,
)

integration_tasks = DbtTaskGenerator(
    dag=dag,
    tag=['vitally', 'heap']
)