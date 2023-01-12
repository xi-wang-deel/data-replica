import os
from datetime import datetime, timedelta
from airflow import DAG
from airflow.models import Variable
from airflow.utils.task_group import TaskGroup
from airflow.operators.bash import BashOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from zendesk_utils import ZendeskApiOperator
from playvox import PlayvoxOperator
from slack_utils import slack_alert
from dbt_utils import DBT_CONFIG

"""
To rerun a given ticket set var zendesk_api_rerun_ticket_id.
The ZendeskApiOperator sets an env variable with the copy query.
The variable name is: "zd_copy_{dataset}" .
"""
default_args = {
    "depends_on_past": False,
    "start_date": datetime(2021, 9, 21),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id="customer_support",
    schedule_interval="*/10 * * * *",
    tags=["zendesk", "playvox", "fivetran", "api", "dbt"],
    default_args=default_args,
    description="Fetch zendesk and playvox data and create data models",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
)

fivetran_group = TaskGroup(group_id="fivetran", dag=dag)
zd_audit_group = TaskGroup(group_id="zd_audits", dag=dag)
zd_link_group = TaskGroup(group_id="zd_links", dag=dag)
playvox_group = TaskGroup(group_id="playvox", dag=dag)
zd_metric_events_group = TaskGroup(group_id="zd_metric_events", dag=dag)

stage_zendesk = FivetranOperator(
    task_id="stage_zendesk",
    fivetran_conn_id="fivetran_conn",
    connector_id="peach_dispatched",
    task_group=fivetran_group,
    execution_timeout=timedelta(minutes=60),
    dag=dag,
)

zendesk_sensor = FivetranSensor(
    task_id="zendesk_sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id="peach_dispatched",
    poke_interval=5,
    execution_timeout=timedelta(minutes=60),
    task_group=fivetran_group,
    dag=dag,
)

zd_audits = ZendeskApiOperator(
    task_id="fetch_audit_history",
    dataset="audits",
    execution_timeout=timedelta(minutes=60),
    task_group=zd_audit_group,
    dag=dag,
)

stage_audits = SnowflakeOperator(
    task_id="stage_audits_api",
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='zd_audits.fetch_audit_history') }}",
    execution_timeout=timedelta(minutes=60),
    task_group=zd_audit_group,
    dag=dag,
)

zd_jira_links = ZendeskApiOperator(
    task_id="fetch_jira_links",
    execution_timeout=timedelta(minutes=60),
    dataset="jira_links",
    task_group=zd_link_group,
    dag=dag,
)

stage_links = SnowflakeOperator(
    task_id="stage_links_api",
    execution_timeout=timedelta(minutes=60),
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='zd_links.fetch_jira_links') }}",
    task_group=zd_link_group,
    dag=dag,
)


zd_metric_events = ZendeskApiOperator(
    task_id="fetch_metric_events",
    execution_timeout=timedelta(minutes=60),
    dataset="metric_events",
    task_group=zd_metric_events_group,
    dag=dag,
)

stage_metric_events = SnowflakeOperator(
    task_id="stage_metric_events",
    execution_timeout=timedelta(minutes=60),
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='zd_metric_events.fetch_metric_events') "
        "}}",
    task_group=zd_metric_events_group,
    dag=dag,
)

delete_dups = SnowflakeOperator(
    dag=dag,
    task_id="delete_dups",
    snowflake_conn_id="snowflake_dbt_conn",
    sql=Variable.get("delete_dups_zendesk_metrics_events"),
    database=os.getenv("SNOWFLAKE_RAW_DB"),
    task_group=zd_metric_events_group,
    schema="api",
)

call_playvox = PlayvoxOperator(
    execution_timeout=timedelta(minutes=60),
    task_id="fetch_playvox_data",
    task_group=playvox_group,
    dag=dag,
)

stage_playvox = SnowflakeOperator(
    task_id="stage_playvox_data",
    execution_timeout=timedelta(minutes=60),
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='playvox.fetch_playvox_data') }}",
    task_group=playvox_group,
    dag=dag,
)

tags = " tag:".join(
    ["zendesk_support", "zendesk_api_audits", "zendesk_api_links", "playvox"]
)

dbt_build = BashOperator(
    dag=dag,
    execution_timeout=timedelta(minutes=60),
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
                 f"--no-write-json build -s tag:{tags} {DBT_CONFIG}",
)

dbt_build_metrics = BashOperator(
    dag=dag,
    execution_timeout=timedelta(minutes=60),
    task_group=zd_metric_events_group,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
                 f"--no-write-json build -s tag:zendesk_metric_events {DBT_CONFIG}",
)

stage_zendesk >> zendesk_sensor >> dbt_build
zd_audits >> stage_audits >> dbt_build
zd_jira_links >> stage_links >> dbt_build
zd_metric_events >> stage_metric_events >> delete_dups >> dbt_build_metrics
call_playvox >> stage_playvox >> dbt_build
