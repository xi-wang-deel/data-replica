import logging
from datetime import datetime
from airflow.models import Variable
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import (
    get_current_folder_name,
)
from dbt_dags.dbt_dev_dbs_refresh.utils import (
    run_dbt,
    run_comparison,
    set_environment_variables,
)

log = logging.getLogger("airflow.task")


default_args = {
    "owner": get_owner("data_platform"),
}


@dag(
    dag_id=get_current_folder_name(),  # dbt_dev_dbs_refresh
    schedule="12 * * * *",
    start_date=datetime(2024, 8, 26),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    description="Applies the most recent dbt changes to the development environment.",
    default_args=default_args,
)
def main():

    @task
    def get_changed_nodes_on_prod():
        """
        Compares manifest states on prod.
        """
        return run_comparison()

    @task
    def refresh_changed_nodes_on_dev(comparison_results):
        """
        Executes dbt run, seed and snapshot on the nodes that were changed on prod.
        This is used to refresh the models on the development environment after a deployment.
        """
        dbt_actions = ["run", "seed", "snapshot"]
        set_environment_variables()
        for action in dbt_actions:
            try:
                if not comparison_results[action]:
                    log.info(f"dbt {action} skipped.")
                    continue
                dbt_command = [
                    action,
                    "--select",
                    " ".join(comparison_results[action]),
                    "--target",
                    "dev_refresh",
                ]
                log.info(f"Running: dbt {' '.join(dbt_command)} ...")
                run_dbt(dbt_command)
            except Exception as e:
                log.error(f"Error running dbt: {e}")
                continue
        Variable.set(
            "s3_manifest_version_id", comparison_results["s3_manifest_version_id"]
        )

    refresh_changed_nodes_on_dev(get_changed_nodes_on_prod())


main()
