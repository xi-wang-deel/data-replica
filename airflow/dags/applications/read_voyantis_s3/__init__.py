from datetime import datetime, timedelta

from airflow.decorators import dag, task
from airflow.models.baseoperator import chain
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from deel_custom_packages.utils.airflow_utils import log
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from applications.read_voyantis_s3.voyantis_utils import copy_files_between_buckets


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2021, 9, 21),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "concurrency": 1,
}


@dag(
    dag_id=get_current_folder_name(),  # read_voyantis_s3
    schedule_interval="@daily" if is_prod() else None,
    tags=["voyantis", "s3", "dbt", "external"],
    default_args=default_args,
    max_active_runs=1,
    concurrency=1,
    description="Loads voyantis data and create data models",
    catchup=False,
    doc_md="README.md",
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    create_schema = SnowflakeOperator(
        task_id="create_schema",
        sql="sql/create_schema.sql",
        snowflake_conn_id="snowflake_load_conn",
    )

    @task
    def read_voyantis_s3():
        return copy_files_between_buckets(
            source_bucket="prod-voyantis-deel-predictions",
            destination_bucket="deel-data",
            prefix="",
            destination_prefix="staging/voyantis/",
        )

    load_predictions = SnowflakeOperator(
        task_id="load_predictions",
        sql="sql/load_predictions.sql",
        snowflake_conn_id="snowflake_load_conn",
    )

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task successfully")

    chain(
        start_task(),
        create_schema,
        read_voyantis_s3(),
        load_predictions,
        end_task(),
    )


main()
