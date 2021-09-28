import datetime
from airflow import DAG
from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    'owner':'Anthony',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 9, 28),
    "email": ["anthony@letsdeel.com"],
    "email_on_failure": False,
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id='ml',
    schedule_interval="0 0 * * 0",
    tags=["ml"],
    default_args=default_args,
    description='Prepare transformed data for ml projects',
    catchup=False,
)

ml_tasks = DbtTaskGenerator(
    dag=dag,
    tag='ml'
)

ml_tasks.map_tasks()
