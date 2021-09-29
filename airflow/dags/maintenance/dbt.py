import os
import datetime
import subprocess
from airflow import DAG
from airflow.models import Variable
from airflow import AirflowException
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator
from airflow.providers.amazon.aws.hooks.s3 import S3Hook

from dbt_utils import DBT_CONFIG
from slack_utils import slack_alert


dbt_files = [
    'catalog.json',
    'manifest.json',
    'run_results.json',
    'index.html'
]

def dbt_commands():
    dbt_command = f"""
    #!/usr/bin/env bash
    dbt clean {DBT_CONFIG}
    dbt docs generate {DBT_CONFIG}
    """
    dbt_script_path = os.path.join('/tmp/', 'dbt_commands.sh')
    with open(dbt_script_path, 'w+') as f: f.write(dbt_command)

    return dbt_script_path


def run_shell(dbt_script_path):
    # Run dbt commands to compile the project
    dbt_run = subprocess.Popen(
        ['sh', dbt_script_path], 
        stdout=subprocess.PIPE, 
        stderr=subprocess.PIPE
    )
    dbt_run.wait()
    (stdout, stderr) = dbt_run.communicate()
    
    if dbt_run.returncode != 0:
        raise AirflowException('Oops.. dbt failed:\nERROR:\n{}\nOUTPUT:\n{}'.format(
            stderr.decode("utf-8"), stdout.decode("utf-8")))

    return


def main():
    # Create sh file with dbt commands and run it
    dbt_script_path = dbt_commands()
    run_shell(dbt_script_path)

    # Write manifest to s3
    bucket_name = Variable.get('s3_bucket')
    key_folder = Variable.get('s3_dbt_folder')
    s3 = S3Hook(aws_conn_id='s3_conn')
    
    for file_name in dbt_files:
        s3.load_file(
            filename='/tmp/dbt_target/' + file_name, 
            key=key_folder + '/' + file_name, 
            bucket_name=bucket_name, 
            replace=True
        )
    return


default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'on_failure_callback': slack_alert,
    'start_date': datetime.datetime(2021,8,29),
}

dag = DAG(
    'refresh_dbt_docs',
    schedule_interval='@daily',
    default_args=default_args,
    tags=['dbt', 'maintenance'],
    description='Clean dbt, create the manifest file and move to s3, as well as installing dbt deps',
    catchup=False
)

export_dbt_docs = PythonOperator(
    task_id='export_dbt_docs', 
    dag=dag, 
    python_callable=main
)

dbt_deps = BashOperator(
    task_id='install_dbt_deps',
    bash_command=f'dbt deps {DBT_CONFIG}',
    dag=dag
)

export_dbt_docs >> dbt_deps