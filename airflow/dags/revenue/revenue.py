import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.dummy_operator import DummyOperator
from airflow.operators.bash import BashOperator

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
    'revenue',
    schedule_interval="15 */1 * * *",
    tags=["deel_platform"],
    default_args=default_args,
    description='Generate, test and store different revenue streams',
    catchup=False,
)

start = DummyOperator(task_id="start", dag=dag)
end = DummyOperator(task_id="end", dag=dag)

dbt_clean = BashOperator(
    task_id='dbt_clean',
    bash_command=f'dbt clean {DBT_CONFIG}',
    dag=dag
)

dbt_run_revenue_streams = BashOperator(
    task_id='dbt_run_revenue_streams',
    bash_command=f'dbt run --models tag:revenue {DBT_CONFIG}',
    dag=dag
)
dbt_data_test_revenue_streams = BashOperator(
    task_id='dbt_data_test_saas_fees',
    bash_command=f'dbt test --data --models tag:revenue {DBT_CONFIG}',
    dag=dag
)

dbt_seed_forecasts = BashOperator(
    task_id='dbt_seed_forecasts',
    bash_command=f'dbt seed --select revenue_forecasts {DBT_CONFIG}',
    dag=dag
)
dbt_run_fact_revenues = BashOperator(
    task_id='dbt_run_revenue_merge',
    bash_command=f'dbt run --models fact_revenues {DBT_CONFIG}',
    dag=dag
)
dbt_run_revenue_stream_dimension = BashOperator(
    task_id='dbt_run_revenue_stream_dimension',
    bash_command=f'dbt run --models tag:revenue_dimensions {DBT_CONFIG}',
    dag=dag
)

start >> dbt_clean >> dbt_run_revenue_streams >> dbt_data_test_revenue_streams >> dbt_seed_forecasts >> dbt_run_fact_revenues >> dbt_run_revenue_stream_dimension >> end