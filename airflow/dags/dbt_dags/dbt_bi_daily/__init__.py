import logging
from datetime import datetime, timedelta
from airflow.decorators import dag, task_group, task
from airflow.utils.trigger_rule import TriggerRule
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.fivetran import CustomFivetranOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.dbt_utils import (
    dbt_post_execution_callback,
)

log = logging.getLogger("airflow.task")

default_args = {
    "owner": get_owner("data_platform"),
}

fivetran_connectors = {
    "google": "subdivision_configuration",
    "facebook": "accompaniment_reversible",
    "bing": "unsoiled_luckily",
}


@dag(
    dag_id=get_current_folder_name(),  # dbt_bi_daily
    schedule="0 */12 * * *",
    start_date=datetime(2025, 5, 29),
    dagrun_timeout=timedelta(minutes=60 * 12),  # 12 hours
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Runs models twice per day at 1200 UTC and 0000 UTC",
    tags=["bi_daily", "dbt", "fivetran"],
)
def main():

    @task
    def start():
        log.info("Starting the DAG execution")

    @task
    def end():
        log.info("Ending the DAG execution")

    @task_group
    def fivetran_sync():
        for connector, fivetran_id in fivetran_connectors.items():
            CustomFivetranOperator(
                task_id=f"fivetran_sync_{connector}",
                fivetran_conn_id="fivetran_conn",
                connector_id=fivetran_id,
                on_failure_callback=slack.send_task_failure_alert,
                retry_delay=timedelta(minutes=5),
                deferrable=False,
            )

    fivetran = fivetran_sync()

    run_dbt = DbtCoreOperator(
        task_id="run_dbt_models",
        dbt_command="dbt --use-experimental-parser build -s tag:bi_daily",
        execution_timeout=timedelta(minutes=90),
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback,
        trigger_rule=TriggerRule.ALL_DONE,  # Ensure this runs even if Fivetran sync fails
    )

    start() >> fivetran >> run_dbt >> end()


main()
