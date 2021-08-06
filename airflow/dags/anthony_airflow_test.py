import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.dummy_operator import DummyOperator
from airflow.operators.bash import BashOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from airflow.utils.task_group import TaskGroup

# Good way to orchestrate at this link:
# https://github.com/astronomer/airflow-dbt-demo

DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'


default_args = {
    'owner':'Anthony',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 8, 6),
    "email": ["anthony@letsdeel.com", "leonardo.chacin@letsdeel.com"],
    "email_on_failure": False
}

dag = DAG(
    'anthony_airflow_test',
    schedule_interval=None,
    default_args=default_args,
    description='Test airflow dbt model',
    catchup=False,
)

with dag:
    run_jobs = TaskGroup("dbt_run")
    test_jobs = TaskGroup("dbt_test")

start = DummyOperator(task_id="start", dag=dag)
end = DummyOperator(task_id="end", dag=dag)

dbt_clean = BashOperator(
    task_id='dbt_clean',
    bash_command=f'dbt clean {DBT_CONFIG}',
    dag=dag
)

dbt_customer_run = BashOperator(
    task_id='dbt_customer_run',
    task_group=run_jobs,
    bash_command=f'dbt run --models dbt_customer_test {DBT_CONFIG}',
    dag=dag
)

dbt_customer_test = BashOperator(
    task_id='dbt_customer_test',
    task_group=test_jobs,
    bash_command=f'dbt test --models dbt_customer_test {DBT_CONFIG}',
    dag=dag
)

dbt_view_customer_run = BashOperator(
    task_id='dbt_view_customer_run',
    task_group=run_jobs,
    bash_command=f'dbt run --models dbt_view_customer_test {DBT_CONFIG}',
    dag=dag
)

dbt_view_customer_test = BashOperator(
    task_id='dbt_view_customer_test',
    task_group=test_jobs,
    bash_command=f'dbt test --models dbt_view_customer_test {DBT_CONFIG}',
    dag=dag
)

start >> dbt_clean
# Separate run tasks
dbt_customer_run >> dbt_customer_test >> end 
dbt_view_customer_run >> dbt_view_customer_test >> end 
# Depends on task
dbt_clean >> dbt_customer_run >> dbt_view_customer_run
