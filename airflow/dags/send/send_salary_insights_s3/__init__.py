from datetime import datetime, timezone
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import dbt_post_execution_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.dbt import DbtCoreOperator
from send.send_salary_insights_s3.utils.salary_insights_utils import (
    CONFIG,
    STAGE,
    unload_to_s3,
    log,
)


default_args = {
    "owner": get_owner("data_platform"),
}


@dag(
    dag_id=get_current_folder_name(),  # send_salary_insights_s3
    schedule=None,
    start_date=datetime(2024, 6, 12),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Unloads salary insights data to S3",
    tags=["s3", "outbound", "salary_insights"],
)
def main():

    build_dbt = DbtCoreOperator(
        task_id="build_dbt",
        dbt_command="dbt build -s tag:s3_unload_salary_insights",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback
    )

    @task
    def unload_data_s3(config):
        """Unloads a table into S3"""
        log.info(f"Unloading {config.get('table_name')}...")
        if not config.get("output_filename"):
            config["output_filename"] = config["table_name"].split(".")[2]
        if config.get("append_date"):
            config["output_filename"] += "_" + datetime.now(timezone.utc).strftime(
                "%Y%m%d"
            )

        config.pop("append_date")
        unload_to_s3(stage=STAGE, **config)

    build_dbt >> unload_data_s3.expand(config=CONFIG)


main()
