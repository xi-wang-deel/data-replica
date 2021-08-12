from airflow import DAG
from airflow.models import Variable
from airflow.operators.bash import BashOperator
import datetime

DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'


default_args = {
    'depends_on_past': False,
    'email': ['leonardo.chacin@letsdeel.com', 'amit@letsdeel.com'],
    'email_on_failure': True,
    'start_date': datetime.datetime(2021,1,1)
}

dag = DAG(
    'sys_checks',
    schedule_interval=None,
    default_args=default_args,
    description='Execute some batch commands to check the sys config.',
)


check_dags_dir = BashOperator(
    task_id='check_dags_dir',
    bash_command='ls -l /usr/local/airflow/dags/',
    do_xcom_push=False,
    dag=dag
)

check_pip = BashOperator(
    task_id='check_pip',
    bash_command='pip3 list',
    do_xcom_push=False,
    dag=dag
)

check_dbt = BashOperator(
    task_id='check_dbt',
    bash_command=f'dbt debug {DBT_CONFIG}',
    do_xcom_push=False,
    dag=dag
)
  
  
check_dags_dir
check_pip
check_dbt