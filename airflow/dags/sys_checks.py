from airflow import DAG
from airflow.operators.bash import BashOperator
import datetime

default_args = {
    'depends_on_past': False,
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
  
check_dags_dir
check_pip