import datetime
from airflow import DAG
from datetime import timedelta
from airflow.operators.bash import BashOperator
from fivetran_provider_async.operators import FivetranOperator
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    slack_miss_sla,
    send_dbt_failure_alert,
)

"""
Push SendGrid data to Snowflake and build mailing list for marketing
"""

sendgrid_id = "hyoid_loosening"

default_args = {
    "owner": "Mat",
    "depends_on_past": True,
    "wait_for_downstream": False,
    "max_active_runs": 1,
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
    "start_date": datetime.datetime(2021, 8, 10),
    "sla": datetime.timedelta(minutes=90),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_mailing_tool
    default_args=default_args,
    schedule_interval="30 3-19/12 * * *",
    tags=["marketing", "fivetran"],
    description="Push SendGrid data to Snowflake and build mailing list for marketing",
    sla_miss_callback=slack_miss_sla,
    max_active_runs=1,
    catchup=False,
)

stage_sendgrid = FivetranOperator(
    task_id="Stage_Sendgid",
    fivetran_conn_id="fivetran_conn",
    connector_id=sendgrid_id,
    execution_timeout=timedelta(minutes=60),
    dag=dag,
    deferrable=False,
)

tags = "mailing"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

stage_sendgrid >> dbt_build
