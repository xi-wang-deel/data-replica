import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.dummy_operator import DummyOperator
from airflow.operators.bash import BashOperator
from airflow.operators.trigger_dagrun import TriggerDagRunOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor
from slack_utils import slack_alert


DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'

default_args = {
    'owner':'Piotr',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 8, 11),
    "email": ["piotr@letsdeel.com"],
    "email_on_failure": False,
    'on_failure_callback': slack_alert 
}

# TODO should every single EL / ELT pipeline start with elt?
dag = DAG(
    dag_id="elt_deel_databases",
    schedule_interval="0 */1 * * *",
    tags=["deel_platform"],
    default_args=default_args,
    description='Extract, load and transform tables from deel databases',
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
# Postgres
dbt_run_postgres_rds = BashOperator(
    task_id='dbt_run_postgres_rds',
    bash_command=f'dbt run --models tag:postgres_rds {DBT_CONFIG}',
    dag=dag
)

dbt_run_stitch_rds = BashOperator(
    task_id='dbt_run_stitch_rds',
    bash_command=f'dbt run --models tag:stitch_rds {DBT_CONFIG}',
    dag=dag
)
dbt_schema_test_postgres_rds = BashOperator(
    task_id='dbt_schema_test_postgres_rds',
    bash_command=f'dbt test --models tag:postgres_rds {DBT_CONFIG}',
    dag=dag
)
dbt_data_tests_postgres_rds = BashOperator(
    task_id='dbt_data_tests_postgres_rds',
    bash_command=f'dbt test --data --models tag:postgres_rds {DBT_CONFIG}',
    dag=dag
)

# Base tables
dbt_run_base = BashOperator(
    task_id='dbt_run_base',
    bash_command=f'dbt run --models tag:base {DBT_CONFIG}',
    dag=dag
)
dbt_test_base = BashOperator(
    task_id='dbt_test_base',
    bash_command=f'dbt test --models tag:base {DBT_CONFIG}',
    dag=dag
)

# Dimension tables
dbt_run_dimensions = BashOperator(
    task_id='dbt_run_dimensions',
    bash_command=f'dbt run --models tag:postgres_rds_dimensions {DBT_CONFIG}',
    dag=dag
)
dbt_test_dimensions = BashOperator(
    task_id='dbt_test_dimensions',
    bash_command=f'dbt test --models tag:postgres_rds_dimensions {DBT_CONFIG}',
    dag=dag
)

# Aggregation tables
dbt_run_aggregations = BashOperator(
    task_id='dbt_run_aggregations',
    bash_command=f'dbt run --models tag:aggregation {DBT_CONFIG}',
    dag=dag
)
dbt_test_aggregations = BashOperator(
    task_id='dbt_test_aggregations',
    bash_command=f'dbt test --models tag:aggregation {DBT_CONFIG}',
    dag=dag
)

trigger = TriggerDagRunOperator(
    task_id="trigger_revenue_dag",
    trigger_dag_id="revenue",
    reset_dag_run=True,
    wait_for_completion=True,
    poke_interval=60,
    dag=dag
)

start >> dbt_clean >> stage_rds >> rds_sensor >> dbt_run_postgres_rds >> dbt_run_stitch_rds >> dbt_schema_test_postgres_rds >> dbt_data_tests_postgres_rds >> dbt_run_base >> dbt_test_base >> dbt_run_dimensions >> dbt_test_dimensions >> dbt_run_aggregations >> dbt_test_aggregations >> trigger >> end
