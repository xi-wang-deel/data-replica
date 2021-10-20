import datetime
from pathlib import Path
from airflow import DAG
from airflow.models import Variable
from airflow.operators.python import PythonOperator
from airflow.providers.amazon.aws.hooks.s3 import S3Hook

from slack_utils import slack_alert
from dbt_utils import DBT_HOME


def main() -> str:
    # Write docs to s3
    dbt_files = [
        'catalog.json',
        'manifest.json',
        'run_results.json',
        'index.html'
    ]

    bucket_name = Variable.get('s3_bucket')
    key_folder = Variable.get('s3_dbt_folder')
    s3 = S3Hook(aws_conn_id='s3_conn')
    
    not_found = []
    for file_name in dbt_files:
        file_path = Path(DBT_HOME + '/target/' + file_name)
        
        if not file_path.exists():
            not_found.append(file_name)
            continue

        s3.load_file(
            filename=file_path, 
            key=key_folder + '/' + file_name, 
            bucket_name=bucket_name, 
            replace=True
        )

    return '\nThere were {} files not found: \n{}'.format(
        len(not_found), '\n'.join(not_found)
    )


default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'on_failure_callback': slack_alert,
    'start_date': datetime.datetime(2021,8,29),
}

dag = DAG(
    'refresh_dbt_docs',
    schedule_interval=None,
    default_args=default_args,
    tags=['dbt', 'maintenance'],
    description='Move dbt docs to s3',
    catchup=False
)

export_dbt_docs = PythonOperator(
    task_id='export_dbt_docs', 
    dag=dag, 
    python_callable=main
)