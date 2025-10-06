import datetime
from airflow.decorators import dag, task
from airflow.operators.python import BranchPythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.operators.bash import CustomBashOperator
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.dbt_utils import dbt_post_execution_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 9, 9),
    "params": {"bash_command": "dbt --use-experimental-parser --no-write-json build --select model_name"},
}


@dag(
    dag_id=get_current_folder_name(),  # adhoc dag
    schedule_interval=None,
    tags=["manual", "adhoc"],
    default_args=default_args,
    description="Adhoc dag loads, manual executions only",
    catchup=False,
)
def main():

    @task
    def start_task():
        log.info("Starting adhoc batch")

    def check_command_type(**kwargs):
        bash_command = kwargs["params"]["bash_command"]
        if bash_command.startswith("dbt"):
            return "run_dbt"
        else:
            return "run_bash"

    branch_task = BranchPythonOperator(
        task_id="check_command_type",
        python_callable=check_command_type,
    )

    run_dbt = DbtCoreOperator(
        task_id="run_dbt",
        dbt_command="{{ params.bash_command }}",
        on_failure_callback=lambda context: dbt_post_execution_callback(context, send_failure_alerts=False),
        on_success_callback=lambda context: dbt_post_execution_callback(context, send_failure_alerts=False),
    )

    run_bash = CustomBashOperator(
        task_id="run_bash",
        bash_command="{{ params.bash_command }}",
    )

    @task(trigger_rule="none_failed_min_one_success")
    def end_task():
        log.info("Ending adhoc batch")

    start_task() >> branch_task >> [run_dbt, run_bash] >> end_task()


main()
