import datetime
from airflow import DAG
from airflow.utils.task_group import TaskGroup
from fivetran_provider_async.operators import FivetranOperator

from deel_custom_packages.utils.slack_utils import slack_alert
from deel_custom_packages.utils.dbt_utils import DbtTaskGenerator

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
    catchup=False,
)

load_group = TaskGroup(group_id="Fivetran", dag=dag)

stage_jira = FivetranOperator(
    task_id="stage_jira",
    connector_id="catch_magazine",
    task_group=load_group,
    dag=dag,
)

jira_tasks = DbtTaskGenerator(dag=dag, tag="jira")

# stage_jira >> jira_sensor
jira_tasks.map_tasks(upstream=[stage_jira])
