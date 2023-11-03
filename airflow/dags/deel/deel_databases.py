import os
import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.utils.task_group import TaskGroup
from airflow.exceptions import AirflowException
from airflow.operators.bash import BashOperator
from airflow.operators.python import BranchPythonOperator, PythonOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator


from deel_custom_packages.utils.airflow_utils import exe_cmd
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.snowflake_utils import (
    check_snapshot_duplicates,
)
from deel.contract_data import insert_contract_data_changes
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    slack_miss_sla,
    send_slack,
    send_task_failure_alert,
    send_dbt_failure_alert,
)
from deel_custom_packages.utils.aws_utils import log_output


default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2021, 8, 11),
    "on_failure_callback": slack_alert,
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
    send_slack(msg, context)
    Variable.set("delete_dups_query", delete_query)
    log_output(output, "warning")
    return "delete_dups"


dag = DAG(
    dag_id="deel_databases",
    schedule_interval="0 */2 * * 1-5"
    if datetime.datetime.utcnow().isoweekday() not in (6, 7)
    else "0 */4 * * 6-7",
    tags=["raw", "fivetran", "deel_platform", "vitally"],
    default_args=default_args,
    description="Extract and load from deel databases",
    sla_miss_callback=slack_miss_sla,
    max_active_runs=1,
    catchup=False,
)

deel_dbs_group = TaskGroup(group_id="deel_dbs", dag=dag)

deel_trigger = FivetranOperator(
    task_id="deel_trigger",
    fivetran_conn_id="fivetran_conn",
    connector_id="palm_continually",
    execution_timeout=datetime.timedelta(minutes=15),
    task_group=deel_dbs_group,
    dag=dag,
    on_failure_callback=send_task_failure_alert,
)

deel_sensor = FivetranSensor(
    task_id="deel_sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id="palm_continually",
    poke_interval=5,
    task_group=deel_dbs_group,
    execution_timeout=datetime.timedelta(minutes=61),
    dag=dag,
    timeout=60 * 60,
)

fivetran_log_trigger = FivetranOperator(
    task_id="fivetran_log_trigger",
    fivetran_conn_id="fivetran_conn",
    connector_id="standstill_excepting",
    execution_timeout=datetime.timedelta(minutes=15),
    task_group=deel_dbs_group,
    dag=dag,
    on_failure_callback=send_task_failure_alert,
)

fivetran_log_sensor = FivetranSensor(
    task_id="fivetran_log_sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id="standstill_excepting",
    poke_interval=5,
    task_group=deel_dbs_group,
    execution_timeout=datetime.timedelta(minutes=10),
    dag=dag,
    timeout=60 * 60,
)

load_check = BashOperator(
    dag=dag,
    task_id="fivetran_load_check",
    execution_timeout=datetime.timedelta(minutes=30),
    bash_command=(
        f"dbt --use-experimental-parser --no-write-json test -m fivetran_load {DBT_CONFIG} "
        f"--vars 'connector_name: deel'"
    ),
)

dbt_build = BranchPythonOperator(
    dag=dag,
    task_id="dbt_build",
    python_callable=build_dbt_models,
    execution_timeout=datetime.timedelta(minutes=150),
    provide_context=True,
    on_failure_callback=send_dbt_failure_alert,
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

(
    deel_trigger
    >> deel_sensor
    >> fivetran_log_trigger
    >> fivetran_log_sensor
    >> load_check
    >> dbt_build
    >> [contract_changes, delete_dups]
)
