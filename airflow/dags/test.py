from airflow import DAG
from airflow.operators.bash import BashOperator
import datetime

default_args = {
    'start_date': datetime.datetime(2021,1,1)
}
def run_dbt(task_id, command):
    return BashOperator(
        task_id=task_id,
        bash_command= "ls -la /usr/local/airflow/.local/lib/python3.7/site-packages/dbt",
        do_xcom_push=False
    )

with DAG('load_user',
    schedule_interval="@daily",
    default_args=default_args, catchup=False) as dag:
    load_user = run_dbt('load_user', 'dbt debug')
