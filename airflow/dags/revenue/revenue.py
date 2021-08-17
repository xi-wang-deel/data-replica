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
    schedule_interval=None,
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

dbt_run_saas_fees = BashOperator(
    task_id='dbt_run_saas_fees',
    bash_command=f'dbt run --models saas_fees {DBT_CONFIG}',
    dag=dag
)
dbt_data_test_saas_fees = BashOperator(
    task_id='dbt_test_saas_fees',
    bash_command=f'dbt test --data saas_fees {DBT_CONFIG}',
    dag=dag
)

dbt_run_fxPayinSpread = BashOperator(
    task_id='dbt_run_fxPayinSpread',
    bash_command=f'dbt run --models fxPayinSpread {DBT_CONFIG}',
    dag=dag
)

dbt_run_fx_payout_spread = BashOperator(
    task_id='dbt_run_fx_payout_spread',
    bash_command=f'dbt run --models fx_payout_spread {DBT_CONFIG}',
    dag=dag
)
dbt_data_test_fx_payout_spread = BashOperator(
    task_id='dbt_data_test_fx_payout_spread',
    bash_command=f'dbt test --data fx_payout_spread {DBT_CONFIG}',
    dag=dag
)

dbt_run_revenue_merge = BashOperator(
    task_id='dbt_run_revenue_merge',
    bash_command=f'dbt run --models revenue_merge {DBT_CONFIG}',
    dag=dag
)

start >> dbt_clean >> dbt_run_saas_fees >> dbt_data_test_saas_fees
dbt_clean >> dbt_run_fx_payout_spread >> dbt_data_test_fx_payout_spread
dbt_clean >> dbt_run_fxPayinSpread
[dbt_data_test_saas_fees, dbt_data_test_fx_payout_spread, dbt_run_fxPayinSpread] >> dbt_run_revenue_merge >> end