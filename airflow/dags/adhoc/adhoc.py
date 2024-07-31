import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 9, 9),
    "on_failure_callback": slack.send_dag_failure_alert,
    "params": {"bash_command": "dbt --use-experimental-parser --no-write-json build --select model_name"},
}

dag = DAG(
    dag_id="adhoc",
    schedule_interval=None,
    tags=["manual", "adhoc"],
    default_args=default_args,
    description="Adhoc dag loads, manual executions only",
    catchup=False,
)

BashOperator(
    dag=dag,
    task_id="adhoc_batch",
    bash_command="{{ params.bash_command }}",
)
