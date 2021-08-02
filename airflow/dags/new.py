from airflow import DAG
from airflow.operators.bash import BashOperator
import datetime

default_args = {
    'start_date': datetime.datetime(2021,1,1)
}
def run_dbt(task_id, command):
    return BashOperator(
        task_id=task_id,
        bash_command= "python -c 'from dbt.main import main; main()' run",
        do_xcom_push=False
    )

with DAG('dbt-test',
    schedule_interval="@daily",
    default_args=default_args, catchup=False) as dag:
    dbt_test = run_dbt('dbt-test', 'dbt debug')
