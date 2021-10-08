import os
import datetime
from datetime import timedelta
from airflow import DAG
from airflow.models import Variable
from airflow.providers.postgres.operators.postgres import PostgresOperator

from slack_utils import slack_alert


sql_folder = Variable.get('sql_home') + '/metabase/'

default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=10),
    'start_date': datetime.datetime(2021, 10, 7),
    'on_failure_callback': slack_alert,
}

dag =  DAG(
    dag_id='metabase_refresh',
    default_args=default_args,
    template_searchpath=sql_folder,
    schedule_interval='30 */6 * * *',
    catchup=False,
    tags=['metabase'],
    description='Refresh metabase models every 6 hours',
)

for file in os.listdir(sql_folder):
    if os.path.isfile(os.path.join(sql_folder, file)):
        PostgresOperator(
            task_id=file.replace('.sql',''),
            postgres_conn_id="postgres_stitch_db",
            sql=file,
            dag=dag,
        )