import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.dummy_operator import DummyOperator
from airflow.operators.bash import BashOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'

default_args = {
    'owner':'Piotr',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 8, 11),
    "email": ["piotr@letsdeel.com"],
    "email_on_failure": False
}

dag = DAG(
    'seed_csv_to_snowflake',
    schedule_interval="0 */4 * * *",
    tags=["csv"],
    default_args=default_args,
    description='Loads all csv files from data folder into snowflake',
    catchup=False,
)

start = DummyOperator(task_id="start", dag=dag)
end = DummyOperator(task_id="end", dag=dag)

dbt_seed = BashOperator(
    task_id='dbt_seed',
    bash_command=f'dbt seed {DBT_CONFIG}',
    dag=dag
)
dbt_run_country_dimension = BashOperator(
    task_id='dbt_run_country_dimension',
    bash_command=f'dbt run -m dim_country {DBT_CONFIG}',
    dag=dag
)

start >> dbt_seed >> dbt_run_country_dimension >> end