import logging
from datetime import datetime
from airflow.models import Variable
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.operators.dbt import DbtCoreOperator
from airflow.utils.trigger_rule import TriggerRule
from deel_custom_packages.utils.os_utils import (
    get_current_folder_name,
)
from dbt_dags.dbt_dev_dbs_refresh.utils import (
    run_comparison,
    DEV_ENVIRONMENT_VARIABLES
)

log = logging.getLogger("airflow.task")


default_args = {
    "owner": get_owner("data_platform"),
}

dbt_actions = ["run", "seed", "snapshot"]


@dag(
    dag_id=get_current_folder_name(),  # dbt_dev_dbs_refresh
    schedule="12 * * * *",
    start_date=datetime(2024, 8, 26),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    description="Applies the most recent dbt changes to the development environment.",
    default_args=default_args,
    tags=["maintenance", "dbt"],
)
def main():

    @task
    def start():
        log.info("Starting DAG execution.")

    @task
    def end():
        log.info("Finishing DAG execution.")

    @task
    def get_changed_nodes_on_prod(**context):
        """
        Compares manifest states on prod.
        """
        comparison_results = run_comparison(context) or {}

        return comparison_results

    @task(trigger_rule=TriggerRule.ALL_DONE)
    def set_s3_manifest_version_id(comparison_results, **context):
        Variable.set(
            "s3_manifest_version_id", comparison_results["s3_manifest_version_id"]
        )

    start_task = start()
    comparison_results_task = get_changed_nodes_on_prod()
    set_s3_manifest_task = set_s3_manifest_version_id(comparison_results_task)

    start_task >> comparison_results_task

    for action in dbt_actions:

        @task.branch(task_id=f"run_{action}")
        def run_action(action, comparison_results, **context):
            if not comparison_results[action]:
                return f"skip_dbt_{action}"

            return f"dbt_{action}"

        @task(task_id=f"skip_dbt_{action}")
        def skip_dbt():
            log.info(f"Skipping dbt {action}.")

        @task(task_id=f"dbt_{action}")
        def run_dbt(action, comparison_results, **context):
            dbt_flags = " ".join(comparison_results[action])

            DbtCoreOperator(
                task_id=f"internal_dbt_{action}",
                dbt_command=f"dbt {action} --select {dbt_flags} --target dev_refresh",
                session_variables=DEV_ENVIRONMENT_VARIABLES
            ).execute(context)

        (
            run_action(action, comparison_results_task)
            >> [skip_dbt(), run_dbt(action, comparison_results_task)]
            >> set_s3_manifest_task
        )

    set_s3_manifest_task >> end()


main()
