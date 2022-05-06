import datetime
import logging
from pathlib import Path
from airflow import DAG
from airflow.models import Variable
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator

from slack_utils import slack_alert
from aws_utils import S3Interface
from dbt_utils import DBT_HOME


def main() -> str:
    # Write docs to s3
    bucket_name = Variable.get('s3-bucket-dbt-docs')
    s3 = S3Interface(bucket_name)

    dbt_files = [
        'catalog.json',
        'manifest.json',
        'run_results.json',
        'index.html'
    ]
    
    not_found = []
    for file_name in dbt_files:
        file_path = Path(DBT_HOME + '/target/' + file_name)

        if not file_path.exists():
            not_found.append(file_name)
            logging.info(f'File not found ' + file_name)
            continue
        
        logging.info(f'Writing File to S3 ' + file_name)

        extra_args = {'ContentType':'text/html'} if file_name == 'index.html' else None
        s3.write(file_path=file_path, replace=True, extra_args=extra_args)
    return '\nThere were {} files not found: \n{}'.format(
        len(not_found), '\n'.join(not_found)
    )


default_args = {
    'owner':'Leo,Bilal',
    'depends_on_past': False,
    'on_failure_callback': slack_alert,
    'start_date': datetime.datetime(2021,8,29),
}

dag = DAG(
    'refresh_dbt_docs',
    schedule_interval='0 */6 * * *',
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

export_dbt_docs