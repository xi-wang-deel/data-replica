import os
import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.exceptions import AirflowException
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import BranchPythonOperator, PythonOperator
from dag_owners.owners import get_owner
from fivetran_provider_async.operators import FivetranOperator

from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator


from deel_custom_packages.operators.anonymization.anonymization import (
    AnonymizationOperator,
    AnonymizationTablesOperator
)
from deel_custom_packages.utils.airflow_utils import exe_cmd
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, upload_dbt_log_to_s3, download_latest_manifest
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import (
    check_snapshot_duplicates,
)
from dbt_dags.dbt_core_deel_databases.contract_data import insert_contract_data_changes
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.aws_utils import log_output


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


def build_dbt_models(**context):
    command = f"dbt --use-experimental-parser build -s tag:hourly {DBT_CONFIG} "
    returncode, output = exe_cmd(command)
    log_output(output, "info")
    if returncode == 0:
        Variable.set("delete_dups_query", "")
        return "contract_changes"

    # Check for dups and delete them
    delete_query = check_snapshot_duplicates()
    if delete_query is None:
        raise AirflowException(
            "No duplicates were found! dbt build Failed with another error!! check the log above for details."
        )
    msg = ":large_blue_circle: Found duplicated snapshots.\n"
    msg += "These are being deleetd and dbt will get built on the next run."
    slack.send_message(msg, context)
    dbt_log_path = os.environ["DBT_LOG_PATH"]
    upload_dbt_log_to_s3(dbt_log_path)
    Variable.set("delete_dups_query", delete_query)
    log_output(output, "warning")
    return "delete_dups"


dag = DAG(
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

start_task = DummyOperator(task_id='start_task', dag=dag)
end_task = DummyOperator(task_id='end_task', dag=dag, trigger_rule="one_success")

download_manifest = PythonOperator(
    dag=dag,
    task_id="download_manifest",
    provide_context=True,
    python_callable=download_latest_manifest,
)

deel_trigger = FivetranOperator(
    task_id="deel_trigger",
    fivetran_conn_id="fivetran_conn",
    connector_id=CONNECTOR_ID,
    execution_timeout=datetime.timedelta(minutes=61),
    dag=dag,
    on_failure_callback=slack.send_task_failure_alert,
    deferrable=False,
)


dbt_build = BranchPythonOperator(
    dag=dag,
    task_id="dbt_build",
    python_callable=build_dbt_models,
    execution_timeout=datetime.timedelta(minutes=150),
    provide_context=True,
    on_failure_callback=slack.send_dbt_failure_alert,
)

delete_dups = SnowflakeOperator(
    dag=dag,
    task_id="delete_dups",
    snowflake_conn_id="snowflake_dbt_conn",
    sql=Variable.get("delete_dups_query"),
    database=os.getenv("SNOWFLAKE_TRANSFORMATION_DB"),
    execution_timeout=datetime.timedelta(minutes=60),
    schema="public",
)

contract_changes = PythonOperator(
    dag=dag, task_id="contract_changes", python_callable=insert_contract_data_changes
)

get_anon_tables = AnonymizationTablesOperator(
    task_id='get_anon_tables',
    dag=dag,
    fivetran_connector=CONNECTOR_ID,
)
anonymize_tables = AnonymizationOperator.partial(
    task_id='anonymize_tables',
    dag=dag,
    sla=None,
).expand(table=get_anon_tables.output)

start_task >> download_manifest >> deel_trigger >> dbt_build >> [contract_changes, delete_dups] >> end_task
start_task >> deel_trigger >> get_anon_tables >> anonymize_tables >> end_task
