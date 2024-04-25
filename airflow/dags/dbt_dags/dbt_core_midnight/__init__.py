import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.custom_snowflake_op import CustomSnowflakeOperator


default_args = {
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 12, 19),
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_core_midnight
    schedule_interval="0 3 * * *",
    tags=["daily"],
    default_args=default_args,
    description="Prepare data for integration with external tools",
    catchup=False,
)

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:daily {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

refresh_external_tables = CustomSnowflakeOperator(
    dag=dag,
    task_id="refresh_external_tables",
    sql="ALTER EXTERNAL TABLE  RAW.API.ext_invoice_summary_reports refresh;",
    script_type="query",
    role="LOADER",
)

[dbt_build, refresh_external_tables]
