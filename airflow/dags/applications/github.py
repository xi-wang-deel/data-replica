import datetime
from airflow import DAG
from airflow.utils.task_group import TaskGroup
from airflow.operators.bash import BashOperator
from fivetran_provider_async.operators import FivetranOperator
from fivetran_provider_async.sensors import FivetranSensor

from deel_custom_packages.utils.slack_utils import slack_alert, send_task_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG

default_args = {
    "owner": "Bilal",
    "depends_on_past": False,
    "start_date": datetime.datetime(2022, 5, 23),
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="github",
    schedule_interval="@daily",
    tags=["github"],
    default_args=default_args,
    description="Extract, load & Transform for github databases",
    catchup=False,
)

load_group = TaskGroup(group_id="Fivetran", dag=dag)

stage_github = FivetranOperator(
    task_id="stage_github",
    fivetran_conn_id="fivetran_conn",
    connector_id="civilisation_insignificant",
    task_group=load_group,
    dag=dag,
    on_failure_callback=send_task_failure_alert,
    deferrable=False,
)

github_sensor = FivetranSensor(
    task_id="github_sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id="civilisation_insignificant",
    poke_interval=5,
    task_group=load_group,
    dag=dag,
    deferrable=False,
)

tags = "github"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
                 f"--no-write-json build -s tag:{tags} {DBT_CONFIG}",
)

stage_github >> github_sensor >> dbt_build
