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

# TODO should every single EL / ELT pipeline start with elt?
dag = DAG(
    'elt_postgres_rds',
    schedule_interval="0 */4 * * *",
    tags=["deel_platform"],
    default_args=default_args,
    description='Extract, load and transform required tables from RDS core database',
    catchup=False,
)

start = DummyOperator(task_id="start", dag=dag)
end = DummyOperator(task_id="end", dag=dag)

stage_rds = FivetranOperator(
    task_id='stage_rds',
    fivetran_conn_id='fivetran_conn',
    connector_id='enjoying_staff',
    dag=dag
)

rds_sensor = FivetranSensor(
    task_id='rds_sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id='enjoying_staff',
    poke_interval=5,
    dag=dag
)

dbt_clean = BashOperator(
    task_id='dbt_clean',
    bash_command=f'dbt clean {DBT_CONFIG}',
    dag=dag
)

# TODO dbt_run_contracts or create_clean_contracts or transtofmation_contracts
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
dbt_data_tests_contracts = BashOperator(
    task_id='dbt_data_tests_contracts',
    bash_command=f'dbt test --data --models tag:postgres_rds_contracts {DBT_CONFIG}',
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
dbt_data_tests_invoices = BashOperator(
    task_id='dbt_data_tests_invoices',
    bash_command=f'dbt test --data --models tag:postgres_rds_invoices {DBT_CONFIG}',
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
dbt_data_tests_transactions = BashOperator(
    task_id='dbt_data_tests_transactions',
    bash_command=f'dbt test --data --models tag:postgres_rds_transactions {DBT_CONFIG}',
    dag=dag
)

dbt_run_dimensions = BashOperator(
    task_id='dbt_run_dimensions',
    bash_command=f'dbt run --models tag:postgres_rds_dimensions {DBT_CONFIG}',
    dag=dag
)

start >> dbt_clean >> stage_rds >> rds_sensor
rds_sensor >> dbt_run_contracts >> dbt_schema_test_contracts >> dbt_data_tests_contracts
rds_sensor >> dbt_run_invoices >> dbt_schema_test_invoices >> dbt_data_tests_invoices
rds_sensor >> dbt_run_transactions >> dbt_schema_test_transactions >> dbt_data_tests_transactions
[dbt_data_tests_contracts, dbt_data_tests_invoices, dbt_data_tests_transactions] >> dbt_run_dimensions >> end