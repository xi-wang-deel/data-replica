import datetime
from airflow import DAG
from airflow.utils.task_group import TaskGroup
from airflow.operators.bash import BashOperator
from fivetran_provider_async.operators import FivetranOperator

from deel_custom_packages.utils.slack_utils import slack_alert, send_task_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG

default_args = {
    "owner": "Bilal",
    "depends_on_past": False,
    "start_date": datetime.datetime(2022, 7, 6),
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="mail_db",
    schedule_interval="0 */1 * * *",
    tags=["mail_db"],
    default_args=default_args,
    description="Extract, load & Transform for email database",
    catchup=False,
)

load_group = TaskGroup(group_id="Fivetran", dag=dag)

stage_mail_db = FivetranOperator(
    task_id="stage_mail_db",
    fivetran_conn_id='fivetran _conn',
    connector_id="bullish_proclamation",
    task_group=load_group,
    timeout_seconds=3600,
    dag=dag,
    on_failure_callback=send_task_failure_alert,
)

tags = "mail_db"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser --no-write-json build -s tag:{tags} {DBT_CONFIG}",
)

stage_mail_db >> dbt_build
