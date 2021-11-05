import csv
from datetime import datetime

from airflow import DAG
from airflow import AirflowException
from airflow.models import Variable
from airflow.providers.amazon.aws.hooks.s3 import S3Hook
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from slack_utils import slack_alert
from utils import make_request

access_key = Variable.get('fixer_key')
file_path = '/tmp/'
file_name = 'fixer_load.csv'


def get_latest_rates() -> str:
    """Request latest USD rates from fixer."""
    base_url = 'http://data.fixer.io/api/'
    endpoint = f'{base_url}latest?access_key={access_key}&base=USD'
    fx = make_request(endpoint).json()

    if not fx['success'] is True:
        error = fx['error']
        raise AirflowException(f'Failed request to {endpoint}\n{error}')

    n_rates = write_csv(fx)

    return f'Wrote {n_rates} currency rates'


def write_csv(fx) -> int:
    """Write JSON into CSV"""
    base_cur = fx['base']
    fx_timestamp =  fx['timestamp']
    fx_timestamp = datetime.utcfromtimestamp(fx_timestamp).strftime('%Y-%m-%d %H:%M:%S')

    with open(file_path + file_name, 'w') as f:
        csv_writer = csv.writer(f)

        for to_cur, val in fx['rates'].items():
            csv_writer.writerow((
                fx_timestamp, 
                base_cur,
                to_cur,
                val
            ))

    s3_write(file_path, file_name)

    return len(fx['rates'])


def s3_write(file_path, file_name):
    bucket_name = Variable.get('s3_bucket')
    s3 = S3Hook(aws_conn_id='s3_conn')
    s3.load_file(
            filename=file_path + file_name, 
            key='staging/' + file_name, 
            bucket_name=bucket_name, 
            replace=True
        )
    return

copy_sql = f"""
    use schema api;

    copy into raw.api.forex_rates(conversion_date, from_currency, to_currency, rate)
    from @s3_stage/{file_name}
    file_format = (format_name = csv_format)
"""


default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'start_date': datetime(2021, 10, 4),
    'on_failure_callback': slack_alert 
}

dag = DAG(
    dag_id='forex_load',
    schedule_interval='*/10 * * * *',
    tags=['api', 'forex'],
    default_args=default_args,
    description='Load forex rates from fixer.io',
    catchup=False,
)

get_rates = PythonOperator(
    task_id='get_rates', 
    dag=dag, 
    python_callable=get_latest_rates
)

load_rates = SnowflakeOperator(
    task_id='load_rates', 
    dag=dag, 
    snowflake_conn_id='snowflake_load_conn', 
    sql=copy_sql
)

get_rates >> load_rates