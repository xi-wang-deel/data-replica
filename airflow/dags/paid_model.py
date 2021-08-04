import datetime

from airflow import DAG
from airflow.providers.postgres.operators.postgres import PostgresOperator


sql_folder = "/usr/local/airflow/dags/sql"
sql_file = "paid_model.sql"

with DAG(
    dag_id="PG_Paid_Model",
    start_date=datetime.datetime(2021, 8, 1),
    template_searchpath=sql_folder,
    schedule_interval="@daily",
    catchup=False,
) as dag:

    refresh_model = PostgresOperator(
        task_id="refresh_paid_model",
        postgres_conn_id="postgres_stitch_db",
        sql=sql_file,
    )