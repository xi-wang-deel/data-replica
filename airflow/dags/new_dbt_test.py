from airflow import DAG
from airflow.operators.bash import BashOperator
import datetime

default_args = {
    'start_date': datetime.datetime(2021,1,1)
}
def run_dbt(task_id, command):
    return BashOperator(
        task_id=task_id,
        bash_command= command,
        do_xcom_push=False
    )

with DAG('load_user_new',
    schedule_interval="@daily",
    default_args=default_args, catchup=False) as dag:
    load_user_new = run_dbt('load_user_new', 'chmod 777 /usr/local/airflow/dags/dbt/logs/dbt.log && dbt debug --profiles-dir /usr/local/airflow/dags/dbt --project-dir /usr/local/airflow/dags/dbt')
