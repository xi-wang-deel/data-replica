import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator


default_args = {
    "owner": "Bilal",
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 9, 22),
    "params": {
        "bash_command": "",
    },
}

dag = DAG(
    dag_id="adhoc_py_runner",
    schedule_interval=None,
    tags=["manual", "adhoc"],
    default_args=default_args,
    description="Adhoc dag to run bash commands without importing any package",
    catchup=False,
)

BashOperator(
    dag=dag,
    task_id="adhoc_batch",
    bash_command="{{ dag_run.conf.get('bash_command', '') }}",
)
