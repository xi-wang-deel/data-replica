import os
import sys
import datetime
import subprocess
from pprint import pprint
from airflow import DAG
from airflow.models import Variable
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator

from slack_utils import slack_alert
from dbt_utils import DBT_HOME, DBT_CONFIG

from utils import read_aws_secret


def test_secret():
    # Test
    try:
        arn = Variable('data_arn')
        var = Variable(arn + '/GITHUB_AUTH_TOKEN')
        print(type(var))
    except:
        pass

    read_aws_secret('GITHUB_AUTH_TOKEN')    
    return

  
def show_path():
    pprint(sys.path)
    return

def ls_dags_dir():
    airflow_home = os.environ['AIRFLOW_HOME']
    ls_dags = subprocess.Popen(
        ['ls', os.path.join(airflow_home, 'dags')], 
        stdout=subprocess.PIPE, 
        stderr=subprocess.PIPE
    )
    ls_dags.wait()
    (stdout, stderr) = ls_dags.communicate()

    print('ERROR:\n{} \nOUTPUT:\n{}'.format(stderr.decode("utf-8") , stdout.decode("utf-8")))
    return


default_args = {
    'depends_on_past': False,
    'email': ['deel_data@letsdeel.com'],
    'email_on_failure': True,
    'on_failure_callback': slack_alert,
    'start_date': datetime.datetime(2021,1,1)
}

dag = DAG(
    'sys_checks',
    schedule_interval=None,
    default_args=default_args,
    description='Execute some batch commands to check the sys config.',
    catchup=False,
)


check_dbt_dir = BashOperator(
    task_id='check_dbt_dir',
    bash_command=f'ls {DBT_HOME}',
    do_xcom_push=False,
    dag=dag
)

check_dags_dir = PythonOperator(
    task_id='check_dags_dir',
    python_callable=ls_dags_dir,
    do_xcom_push=False,
    dag=dag
)

check_path = PythonOperator(
    task_id='check_path',
    python_callable=show_path,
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

check_envs = BashOperator(
    task_id='check_envs',
    bash_command='env',
    do_xcom_push=False,
    dag=dag
)
  
test_aws_secret = PythonOperator(
    task_id='test_secret',
    python_callable=test_secret,
    do_xcom_push=False,
    dag=dag
)