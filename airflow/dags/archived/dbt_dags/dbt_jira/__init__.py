import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from fivetran_provider_async.operators import FivetranOperator

from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    send_task_failure_alert,
    send_dbt_failure_alert,
)
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name

default_args = {
    "owner": "Martin",
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 10, 15),
    "email": ["martin.wanjiru@letsdeel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_jira
    schedule_interval="0 */1 * * *",
    tags=["jira"],
    default_args=default_args,
    description="Extract, load & Transform for jira databases",
    max_active_runs=1,
    catchup=False,
)

stage_jira = FivetranOperator(
    task_id="stage_jira",
    fivetran_conn_id="fivetran_conn",
    connector_id="catch_magazine",
    dag=dag,
    on_failure_callback=send_task_failure_alert,
    deferrable=False,
)

tags = "jira"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

stage_jira >> dbt_build
