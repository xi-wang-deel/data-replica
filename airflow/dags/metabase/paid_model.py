import datetime
from datetime import timedelta
from airflow import DAG
from airflow.models import Variable
from airflow.providers.postgres.operators.postgres import PostgresOperator

SQL_HOME = Variable.get('sql_home')
sql_file = "paid_model.sql"

default_args = {
    'owner':'Mat',
    'depends_on_past': False,
    'retries': 2,
    'retry_delay': timedelta(minutes=10),
    'start_date': datetime.datetime(2021, 8, 1)
}

with DAG(
    dag_id="Stitch_Paid_Model",
    default_args=default_args,
    template_searchpath=SQL_HOME,
    schedule_interval="30 7 * * *",
    catchup=False,
    tags=['metabase'],
    description='Execute SQL to maintain the paid model.',
) as dag:

    refresh_model = PostgresOperator(
        task_id="refresh_paid_model",
        postgres_conn_id="postgres_stitch_db",
        sql=sql_file,
    )