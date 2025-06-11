import datetime
from airflow import DAG
from dag_owners.owners import get_owner
from deel_custom_packages.operators.bash import CustomBashOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 9, 9),
    "params": {"bash_command": "dbt --use-experimental-parser --no-write-json build --select model_name"},
}

dag = DAG(
    dag_id=get_current_folder_name(),  # adhoc dag
    schedule_interval=None,
    tags=["manual", "adhoc"],
    default_args=default_args,
    description="Adhoc dag loads, manual executions only",
    catchup=False,
)

CustomBashOperator(
    dag=dag,
    task_id="adhoc_batch",
    bash_command="{{ params.bash_command }}",
)
