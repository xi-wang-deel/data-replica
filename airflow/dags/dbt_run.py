import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.bash import BashOperator


DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'


default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021,1,1)
}

dag = DAG(
    'dbt_adhoc',
    schedule_interval=None,
    default_args=default_args,
    description='An Airflow DAG to invoke simple dbt commands',
)

dbt_run = BashOperator(
    task_id='dbt_run',
    bash_command=f'dbt run {DBT_CONFIG} -m db_ref_test',
    dag=dag
)

dbt_test = BashOperator(
    task_id='dbt_test',
    bash_command=f'dbt test {DBT_CONFIG} -m db_ref_test',
    dag=dag
)
dbt_run >> dbt_test
