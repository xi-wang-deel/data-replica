import os
import datetime
import logging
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
    write_dbt_build_log_parser_snowflake,
)
from deel.contract_data import insert_contract_data_changes
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    slack_miss_sla,
    send_slack,
    send_slack_message_api,
    send_task_failure_alert,
)
from deel_custom_packages.utils.dbt_log_parser import DBTLogParser
from deel_custom_packages.utils.aws_utils import S3Interface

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
    def parse_log_and_notify(dbt_target):
        """finds errors in models and slacks the model Owner's team"""

        manifest_file_path = f"{dbt_target}/manifest.json"
        run_results_file_path = f"{dbt_target}/run_results.json"
        logging.info(f"Manifest file path: {manifest_file_path}")
        logging.info(f"run_results file path: {run_results_file_path}")
        logging.info("loading data to s3...")
        s3 = S3Interface()
        s3.write(file_path=manifest_file_path, key_folder="staging")
        s3.write(file_path=run_results_file_path, key_folder="staging")
        parser = DBTLogParser(manifest_file_path, run_results_file_path, True)
        data = parser.dbt_log_parser()
        msg = """<!here> A DBT model or test owned by this team has experienced a warning or failure. <{url}|*Log*>
        ```\n{table} ```
        """
        if not data.empty:
            for slack_channel in set(data["slack_id"]):
                filtered_df = data.loc[
                    data["slack_id"] == slack_channel,
                    ["model_owner", "path", "status", "depends_on", "message"],
                ]
                table = filtered_df.to_markdown(tablefmt="grid", index=False)
                final_msg = msg.format(
                    table=table, url=context.get("task_instance").log_url
                )
                send_slack_message_api(
                    message=final_msg,
                    context=context,
                    channel=slack_channel,
                )
            write_dbt_build_log_parser_snowflake(data, context)

    def log_output(output, log_level="info"):
        """
         Logs the cmd output line by line
        This prevents the 256 kb per event limit on AWS cloud watch
        """
        for log_line in output.split("\n"):
            if log_level == "info":
                logging.info(log_line)
            elif log_level == "warning":
                logging.warning(log_line)

    dbt_target = "/tmp/dbt_target/deel_databases"
    command = (
        f"dbt --use-experimental-parser build -s tag:hourly {DBT_CONFIG} "
        f"--target-path {dbt_target};"
    )
    returncode, output = exe_cmd(command)
    log_output(output, "info")
    parse_log_and_notify(dbt_target)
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

load_check = BashOperator(
    dag=dag,
    task_id="fivetran_load_check",
    execution_timeout=datetime.timedelta(minutes=30),
    bash_command=f"dbt --use-experimental-parser --no-write-json test -m fivetran_load {DBT_CONFIG}",
)

dbt_build = BranchPythonOperator(
    dag=dag,
    task_id="dbt_build",
    python_callable=build_dbt_models,
    execution_timeout=datetime.timedelta(minutes=150),
    provide_context=True,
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
    >> load_check
    >> dbt_build
    >> [contract_changes, delete_dups]
)
