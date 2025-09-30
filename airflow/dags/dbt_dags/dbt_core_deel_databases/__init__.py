import os
import datetime
import logging

from airflow.decorators import dag, task

from airflow.models import Variable

from airflow.exceptions import AirflowException

from airflow.operators.python import PythonOperator, BranchPythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from dag_owners.owners import get_owner

from deel_custom_packages.operators.fivetran import CustomFivetranOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator

from deel_custom_packages.utils.dbt_utils import (
    DBT_CONFIG,
    upload_dbt_log_to_s3,
    download_latest_manifest,
    dbt_post_execution_callback,
)
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import (
    check_snapshot_duplicates,
)
from dbt_dags.dbt_core_deel_databases.contract_data import insert_contract_data_changes
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import DatasetEnum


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


def on_dbt_success_callback(context):
    logger.info(
        "The dbt models were successfully executed, cleaning delete_dups_query variable."
    )
    context["task_instance"].xcom_push(key="dbt_executed_successfully", value=True)
    dbt_post_execution_callback(context=context)
    Variable.set("delete_dups_query", "")


def on_dbt_failure_callback(context):
    logger.info("=== Starting on_dbt_failure_callback ===")
    logger.info(
        "The dbt core model execution failed. Checking if there are duplicated records."
    )

    context["task_instance"].xcom_push(key="dbt_executed_successfully", value=False)

    try:
        logger.info("Checking for snapshot duplicates...")
        delete_query = check_snapshot_duplicates()

        if not delete_query:
            logger.info("No duplicates found, raising AirflowException")
            raise AirflowException(
                "No duplicates were found! dbt build Failed with another error!"
                "check the log of dbt build task for details."
            )

        logger.info("Duplicates found, sending Slack message and setting variables")
        msg = ":large_blue_circle: Found duplicated snapshots.\n"
        msg += "These are being deleetd and dbt will get built on the next run."

        slack.send_message(msg, context)

        Variable.set("delete_dups_query", delete_query)

        dbt_log_path = os.environ["DBT_LOG_PATH"]
        upload_dbt_log_to_s3(dbt_log_path)
        logger.info("Successfully completed try block")
    except Exception as e:
        logger.error(f"Exception in try block: {e}")
        Variable.set("delete_dups_query", "")
        raise e
    finally:
        dbt_post_execution_callback(context=context)


def branch_execution(**context):
    dbt_executed_successfully = context["task_instance"].xcom_pull(
        task_ids="dbt_build", key="dbt_executed_successfully"
    )

    delete_query = Variable.get("delete_dups_query", "")

    if dbt_executed_successfully:
        return "contract_changes"

    if not dbt_executed_successfully and delete_query != "":
        return "delete_dups"

    return "skip_all"


@dag(
    dag_id=get_current_folder_name(),  # dbt_core_deel_databases
    schedule_interval="0 */2 * * *",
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

    @task(task_id="skip_all")
    def skip_all():
        logger.info(
            "DBT execution has failed and no duplicates were found, skipping all executions."
        )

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

    dbt_build = DbtCoreOperator(
        task_id="dbt_build",
        dbt_command=f"dbt --use-experimental-parser build -s tag:hourly {DBT_CONFIG} ",
        execution_timeout=datetime.timedelta(minutes=240),
        on_failure_callback=on_dbt_failure_callback,
        on_success_callback=on_dbt_success_callback,
        outlets=[
            DatasetEnum.CORE_DEEL_DATABASES.value
        ],  # pushes dataset event to trigger other dags.
    )

    branch_workflow = BranchPythonOperator(
        task_id="check_dbt_execution",
        python_callable=branch_execution,
        trigger_rule="all_done",
        outlets=[
            DatasetEnum.DBT_CORE_DEEL_DATABASES__CHECK_DBT_EXECUTION.value
        ],
    )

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
        task_id="contract_changes", python_callable=insert_contract_data_changes
    )

    # Adding this to avoid data accumulation on the Publication Slot. See DP-1646 for more details.
    deel_trigger_2 = CustomFivetranOperator(
        task_id="deel_trigger_2",
        fivetran_conn_id="fivetran_conn",
        connector_id=CONNECTOR_ID,
        execution_timeout=datetime.timedelta(minutes=61),
        on_failure_callback=slack.send_task_failure_alert,
        deferrable=False,
        trigger_rule="all_done",
    )
    (
        start_task()
        >> download_manifest()
        >> deel_trigger
        >> dbt_build
        >> branch_workflow
        >> [delete_dups, contract_changes, skip_all()]
        >> deel_trigger_2
        >> end_task()
    )


dbt_deel_core_databases()
