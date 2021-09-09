import os
import datetime
import subprocess
from airflow import DAG
from airflow import AirflowException
from airflow.models import Variable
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


def copy_to_s3(file_path, s3_key, s3_bucket):
    s3 = S3Hook(aws_conn_id='s3_conn')
    s3.load_file(file_path, s3_key, s3_bucket, True)
    
    return


def dbt_commands():
    dbt_command = f"""
    #!/usr/bin/env bash
    dbt clean {DBT_CONFIG}
    dbt docs generate {DBT_CONFIG}
    """
    dbt_script_path = os.path.join('/tmp/', 'dbt_commands.sh')
    with open(dbt_script_path, 'w+') as f: f.write(dbt_command)

    return dbt_script_path


def main():
    # Create sh file with dbt commands
    dbt_script_path = dbt_commands()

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

    # Write manifest to s3
    bucket_name = Variable.get('s3_bucket')
    key_folder = Variable.get('s3_dbt_folder')
    for file_name in dbt_files:
        copy_to_s3(
            file_path='/tmp/dbt_target/' + file_name,
            s3_key=key_folder + '/' + file_name,
            s3_bucket=bucket_name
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
    tags= ["maintenance", "dbt"],
    description='Create manifest file and move to s3',
    catchup=False,
)

export_dbt_docs = PythonOperator(
    task_id='export_dbt_docs', 
    dag=dag, 
    python_callable=main
)

export_dbt_docs