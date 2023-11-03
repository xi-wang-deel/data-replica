import datetime
from airflow import DAG
from airflow.utils.task_group import TaskGroup
from airflow.operators.bash import BashOperator
from fivetran_provider_async.operators import FivetranOperator
from fivetran_provider_async.sensors import FivetranSensor

from deel_custom_packages.utils.slack_utils import slack_alert, send_task_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG

default_args = {
    "owner": "Piotr",
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 10, 15),
    "email": ["piotr@letsdeel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="jira",
    schedule_interval="0 */1 * * *",
    tags=["jira"],
    default_args=default_args,
    description="Extract, load & Transform for jira databases",
    max_active_runs=1,
    catchup=False,
)

load_group = TaskGroup(group_id="Fivetran", dag=dag)

stage_jira = FivetranOperator(
    task_id="stage_jira",
    fivetran_conn_id="fivetran_conn",
    connector_id="catch_magazine",
    task_group=load_group,
    dag=dag,
    on_failure_callback=send_task_failure_alert,
    deferrable=False,
)

jira_sensor = FivetranSensor(
    task_id="jira_sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id="catch_magazine",
    poke_interval=5,
    task_group=load_group,
    dag=dag,
    deferrable=False,
)

tags = "jira"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
    f"--no-write-json build -s tag:{tags} {DBT_CONFIG}",
)

stage_jira >> jira_sensor >> dbt_build
