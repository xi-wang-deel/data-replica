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
    'elt_postgres_rds',
    schedule_interval=None,
    default_args=default_args,
    description='Extract, load and transform required tables from RDS core database',
    catchup=False,
)

start = DummyOperator(task_id="start", dag=dag)
end = DummyOperator(task_id="end", dag=dag)

dbt_clean = BashOperator(
    task_id='dbt_clean',
    bash_command=f'dbt clean {DBT_CONFIG}',
    dag=dag
)

dbt_run_contracts = BashOperator(
    task_id='dbt_run_contracts',
    bash_command=f'dbt run --models public_contracts {DBT_CONFIG}',
    dag=dag
)
dbt_schema_test_contracts = BashOperator(
    task_id='dbt_schema_test_contracts',
    bash_command=f'dbt test --models public_contracts {DBT_CONFIG}',
    dag=dag
)
dbt_data_test_contracts = BashOperator(
    task_id='dbt_data_test_contracts',
    bash_command=f'dbt test --data contracts_test_1 {DBT_CONFIG}',
    dag=dag
)

dbt_run_invoices = BashOperator(
    task_id='dbt_run_invoices',
    bash_command=f'dbt run --models public_invoices {DBT_CONFIG}',
    dag=dag
)
dbt_schema_test_invoices = BashOperator(
    task_id='dbt_schema_test_invoices',
    bash_command=f'dbt test --models public_invoices {DBT_CONFIG}',
    dag=dag
)

dbt_run_transactions = BashOperator(
    task_id='dbt_run_transactions',
    bash_command=f'dbt run --models public_transactions {DBT_CONFIG}',
    dag=dag
)
dbt_schema_test_transactions = BashOperator(
    task_id='dbt_schema_test_transactions',
    bash_command=f'dbt test --models public_transactions {DBT_CONFIG}',
    dag=dag
)

start >> dbt_clean >> dbt_run_contracts >> dbt_schema_test_contracts >> dbt_data_test_contracts >> end
start >> dbt_clean >> dbt_run_invoices >> dbt_schema_test_invoices >> end
start >> dbt_clean >> dbt_run_transactions >> dbt_schema_test_transactions >> end