import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.dummy_operator import DummyOperator
from airflow.operators.bash import BashOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from airflow.utils.task_group import TaskGroup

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
    'postgres_rds_elt',
    schedule_interval=None,
    default_args=default_args,
    description='Extract, load and transform all tables from RDS core database',
    catchup=False,
)

start = DummyOperator(task_id="start", dag=dag)
end = DummyOperator(task_id="end", dag=dag)

dbt_clean = BashOperator(
    task_id='dbt_clean',
    bash_command=f'dbt clean {DBT_CONFIG}',
    dag=dag
)

dbt_contracts_run = BashOperator(
    task_id='dbt_contracts_run',
    bash_command=f'dbt run --models contracts {DBT_CONFIG}',
    dag=dag
)

start >> dbt_clean --target snowflake_transformation >> dbt_contracts_run --target snowflake_transformation >> end