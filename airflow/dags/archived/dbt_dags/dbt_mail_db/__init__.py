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
    "owner": "Bilal",
    "depends_on_past": False,
    "start_date": datetime.datetime(2022, 7, 6),
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_mail_db
    schedule_interval="0 */1 * * *",
    tags=["mail_db"],
    default_args=default_args,
    description="Extract, load & Transform for email database",
    catchup=False,
)

stage_mail_db = FivetranOperator(
    task_id="stage_mail_db",
    fivetran_conn_id="fivetran_conn",
    connector_id="bullish_proclamation",
    deferrable=False,
    dag=dag,
    on_failure_callback=send_task_failure_alert,
)

tags = "mail_db"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

stage_mail_db >> dbt_build
