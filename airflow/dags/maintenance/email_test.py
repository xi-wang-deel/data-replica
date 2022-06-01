from datetime import datetime
from airflow import DAG
# from airflow.operators.email_operator import EmailOperator
from airflow.operators.email import EmailOperator

default_args = {
    'depends_on_past': False,
    'wait_for_downstream': False,
    'max_active_runs': 1,
    'start_date': datetime(2021, 8, 11),
    "email": ["leonardo.chacin@deel.com"],
    "email_on_failure": True,
    'retries': 0,
}

with DAG(
    dag_id='email_test',
    schedule_interval=None,
    default_args=default_args,
    catchup=False,
) as dag:
    EmailOperator(
        task_id='send_email',
        to='leonardo.chacin@deel.com',
        subject='Airflow Test',
        html_content='This is a test',
    )