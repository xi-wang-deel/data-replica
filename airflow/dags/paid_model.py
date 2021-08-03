import datetime

from airflow import DAG
from airflow.providers.postgres.operators.postgres import PostgresOperator


with DAG(
    dag_id="PG_Paid_Model",
    start_date=datetime.datetime(2021, 8, 1),
    schedule_interval="@once",
    catchup=False,
) as dag:
    create_pet_table = PostgresOperator(
        task_id="create_test_table",
        postgres_conn_id="postgres_core_dev",
        sql="create table deel.public.leo_test (id int);",
    )