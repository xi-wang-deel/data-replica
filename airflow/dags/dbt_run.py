from airflow import DAG
from airflow.models import Variable
from airflow.operators.bash import BashOperator
import datetime

DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'


default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021,1,1)
}

dag = DAG(
    'dbt_clean_run',
    schedule_interval=None,
    default_args=default_args,
    description='An Airflow DAG to invoke simple dbt commands',
)

dbt_clean = BashOperator(
    task_id='dbt_clean',
    bash_command=f'dbt clean {DBT_CONFIG}',
    dag=dag
)

dbt_run = BashOperator(
    task_id='dbt_run',
    bash_command=f'dbt run {DBT_CONFIG}',
    dag=dag
)

dbt_test = BashOperator(
    task_id='dbt_test',
    bash_command=f'dbt test {DBT_CONFIG}',
    dag=dag
)

dbt_clean >> dbt_run >> dbt_test
