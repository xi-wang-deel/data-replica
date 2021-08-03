import datetime

from airflow import DAG
from airflow.providers.postgres.operators.postgres import PostgresOperator


sql_folder = "/usr/local/airflow/dags/sql"
sql_file = "table_test.sql"

with DAG(
    dag_id="PG_Paid_Model",
    start_date=datetime.datetime(2021, 8, 1),
    template_searchpath=sql_folder,
    schedule_interval="@once",
    catchup=False,
) as dag:

    create_pet_table = PostgresOperator(
        task_id="create_test_table",
        postgres_conn_id="postgres_core_dev",
        sql=sql_file,
    )