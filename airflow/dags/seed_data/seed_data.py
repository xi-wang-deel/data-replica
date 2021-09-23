import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert, DBT_CONFIG


default_args = {
    'owner':'Piotr',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 8, 11),
    "email": ["piotr@letsdeel.com"],
    "email_on_failure": False,
    'on_failure_callback': slack_alert,
}

dag = DAG(
    'seed_csv_to_snowflake',
    schedule_interval="0 0 * * *",
    tags=["manual", "csv"],
    default_args=default_args,
    description='Loads all csv files from data folder into snowflake',
    catchup=False,
)

dbt_seed = BashOperator(
    task_id='dbt_seed',
    bash_command=f'dbt seed {DBT_CONFIG}',
    dag=dag
)

seed_tasks = DbtTaskGenerator(
    dag=dag,
    tag='seed'
)

seed_tasks.map_tasks(upstream=dbt_seed)
