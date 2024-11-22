import os
import datetime
import logging

from airflow.decorators import dag, task

from airflow.models import Variable

from airflow.exceptions import AirflowException

from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from dag_owners.owners import get_owner

from deel_custom_packages.operators.fivetran import CustomFivetranOperator
from deel_custom_packages.operators.bash import CustomBashOperator

from deel_custom_packages.utils.dbt_utils import (
    DBT_CONFIG,
    upload_dbt_log_to_s3,
    download_latest_manifest
)
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import (
    check_snapshot_duplicates,
)
from dbt_dags.dbt_core_deel_databases.contract_data import insert_contract_data_changes
from deel_custom_packages.utils.slack_utils import slack


CONNECTOR_ID = "palm_continually"
default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2021, 8, 11),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 0,
    "retry_delay": datetime.timedelta(minutes=1),
    "sla": datetime.timedelta(minutes=120),
}

logger = logging.getLogger("airflow.task")


@dag(
    dag_id=get_current_folder_name(),  # dbt_core_deel_databases
    schedule_interval=(
        "0 */2 * * 1-5"
        if datetime.datetime.utcnow().isoweekday() not in (6, 7)
        else "0 */4 * * 6-7"
    ),
    tags=["raw", "fivetran", "deel_platform"],
    default_args=default_args,
    description="Extract and load from deel databases",
    sla_miss_callback=slack.send_miss_sla,
    max_active_runs=1,
    catchup=False,
)
def dbt_deel_core_databases():

    @task(task_id="start_task")
    def start_task():
        logger.info("Starting DAG execution.")

    @task(task_id="end_task", trigger_rule="none_failed")
    def end_task():
        logger.info("Finishing DAG execution.")

    @task(task_id="download_manifest", provide_context=True)
    def download_manifest():
        logger.info("Downloading DBT Manifest.")
        download_latest_manifest()

    deel_trigger = CustomFivetranOperator(
        task_id="deel_trigger",
        fivetran_conn_id="fivetran_conn",
        connector_id=CONNECTOR_ID,
        execution_timeout=datetime.timedelta(minutes=61),
        on_failure_callback=slack.send_task_failure_alert,
        deferrable=False,
    )

    @task.branch(
        execution_timeout=datetime.timedelta(minutes=150),
        provide_context=True,
        on_failure_callback=slack.send_dbt_failure_alert
    )
    def dbt_build(**context):
        logger.info("Starting dbt build execution for core database models.")

        dbt_command = f"dbt --use-experimental-parser build -s tag:hourly {DBT_CONFIG} "

        try:
            CustomBashOperator(
                task_id="dbt_build",
                bash_command=dbt_command
            ).execute(context=context)

            Variable.set("delete_dups_query", "")

            return "contract_changes"
        except Exception as ex:
            logger.warning(f"Error on executing dbt build, going to the exception workflow. Details: {ex}")

        delete_query = check_snapshot_duplicates()

        if not delete_query:
            raise AirflowException(
                "No duplicates were found! dbt build Failed with another error!! check the log above for details."
            )

        msg = ":large_blue_circle: Found duplicated snapshots.\n"
        msg += "These are being deleetd and dbt will get built on the next run."

        slack.send_message(msg, context)

        Variable.set("delete_dups_query", delete_query)

        dbt_log_path = os.environ["DBT_LOG_PATH"]
        upload_dbt_log_to_s3(dbt_log_path)

        return "delete_dups"

    delete_dups = SnowflakeOperator(
        task_id="delete_dups",
        snowflake_conn_id="snowflake_dbt_conn",
        sql=Variable.get("delete_dups_query"),
        database=os.getenv("SNOWFLAKE_TRANSFORMATION_DB"),
        execution_timeout=datetime.timedelta(minutes=60),
        warehouse="TRANSFORMING",
        role="TRANSFORMER",
        schema="public",
    )

    contract_changes = PythonOperator(
        task_id="contract_changes",
        python_callable=insert_contract_data_changes
    )

    start_task() >> download_manifest() >> deel_trigger >> dbt_build() >> [contract_changes, delete_dups] >> end_task()


dbt_deel_core_databases()
