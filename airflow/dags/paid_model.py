import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.providers.postgres.operators.postgres import PostgresOperator

SQL_HOME = Variable.get('sql_home')
sql_file = "paid_model.sql"

default_args = {
    'owner':'Mat',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 8, 1)
}

with DAG(
    dag_id="Stitch_Paid_Model",
    default_args=default_args,
    template_searchpath=SQL_HOME,
    schedule_interval="@daily",
    catchup=False,
    description='Execute SQL to maintain the paid model.',
) as dag:

    refresh_model = PostgresOperator(
        task_id="refresh_paid_model",
        postgres_conn_id="postgres_stitch_db",
        sql=sql_file,
    )