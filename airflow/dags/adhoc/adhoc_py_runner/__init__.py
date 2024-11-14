import datetime
from airflow import DAG
from dag_owners.owners import get_owner
from deel_custom_packages.operators.bash import CustomBashOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 9, 22),
    "params": {
        "bash_command": "",
    },
}


dag = DAG(
    dag_id=get_current_folder_name(),  # adhoc_py_runner
    schedule_interval=None,
    tags=["manual", "adhoc"],
    default_args=default_args,
    description="Adhoc dag to run bash commands without importing any package",
    catchup=False,
)

CustomBashOperator(
    dag=dag,
    task_id="adhoc_batch",
    bash_command="{{ dag_run.conf.get('bash_command', '') }}",
)
