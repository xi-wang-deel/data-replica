import os
from datetime import datetime, timedelta
from airflow import DAG
import logging
from airflow.utils.task_group import TaskGroup
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.operators.fivetran import CustomFivetranOperator

from deel_custom_packages.operators.zendesk_utils import ZendeskApiOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, download_latest_manifest, dbt_post_execution_callback
from deel_custom_packages.utils.snowflake_utils import (
    check_table_duplicates,
    remove_table_duplicates,
    snowflake_connection,
)
from configs.customer_support import TABLES
from deel_custom_packages.utils.airflow_utils import is_prod

"""
To rerun a given ticket set var zendesk_api_rerun_ticket_id.
The ZendeskApiOperator sets an env variable with the copy query.
The variable name is: "zd_copy_{dataset}" .
"""
TARGET_WAREHOUSE = "customer_support"
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")


def check_duplicate_step():
    db = os.getenv("SNOWFLAKE_RAW_DB")
    with snowflake_connection() as con:
        for table, unique_key in TABLES.items():
            table_name = f"{db}.{table}"
            dupes = check_table_duplicates(con, table_name, unique_key)
            if dupes.rowcount > 0:
                logging.info(f"Found {str(dupes.rowcount)} duplicate row(s).")
                remove_table_duplicates(con, table_name, unique_key)


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2021, 9, 21),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_core_customer_support
    schedule_interval="0 * * * *" if is_prod() else None,
    tags=["zendesk", "fivetran", "api", "dbt", "cs"],
    default_args=default_args,
    description="Fetch zendesk and CS data and create data models",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=210),
    catchup=False,
)

start_task = DummyOperator(task_id="start_task", dag=dag)
end_task = DummyOperator(task_id="end_task", dag=dag, trigger_rule="one_success")

download_manifest = PythonOperator(
    dag=dag,
    task_id="download_manifest",
    provide_context=True,
    python_callable=download_latest_manifest,
)

zd_audit_group = TaskGroup(group_id="zd_audits", dag=dag)
zd_link_group = TaskGroup(group_id="zd_links", dag=dag)
zd_metric_events_group = TaskGroup(group_id="zd_metric_events", dag=dag)

stage_zendesk = CustomFivetranOperator(
    task_id="stage_zendesk",
    fivetran_conn_id="fivetran_conn",
    connector_id="peach_dispatched",
    execution_timeout=timedelta(minutes=60),
    poll_frequency=60,
    dag=dag,
    on_failure_callback=slack.send_task_failure_alert,
    deferrable=False,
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
    sql=f"USE ROLE {role};" + "{{ task_instance.xcom_pull(task_ids='zd_metric_events.fetch_metric_events') "
    "}}",
    task_group=zd_metric_events_group,
    dag=dag,
)


tags = " tag:".join(["zendesk_support", "zendesk_api_audits", "zendesk_api_links"])

dbt_build = DbtCoreOperator(
    dag=dag,
    execution_timeout=timedelta(minutes=120),
    task_id="dbt_build",
    dbt_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG} --target {TARGET_WAREHOUSE}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)

dbt_build_metrics = DbtCoreOperator(
    dag=dag,
    execution_timeout=timedelta(minutes=60),
    task_group=zd_metric_events_group,
    task_id="dbt_build_metrics",
    dbt_command=(
        f"dbt --use-experimental-parser build -s tag:zendesk_metric_events {DBT_CONFIG}"
        f" --target {TARGET_WAREHOUSE}"
    ),
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)

remove_duplicates = PythonOperator(
    dag=dag, task_id="remove_duplicates", python_callable=check_duplicate_step
)


def load_delta(ti):
    copy_query = ti.xcom_pull(task_ids="zd_logs_get_data", key="return_value")
    logging.info(f"Loading data into {raw_db}.API.ZD_TICKET_AUDIT_LOGS_DELTA...")

    with snowflake_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(f"use role {role};")
        cursor.execute(f"use warehouse {warehouse};")
        for statement in copy_query.split(";"):
            cursor.execute(statement)
    logging.info(copy_query)


def merge_data():
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    merge_sql = f"""
        insert into {raw_db}.API.ZD_TICKET_AUDIT_LOGS
        select delta.*,
            current_timestamp() as _audit_created_date,
            'AIRFLOW' as _audit_created_by
        from {raw_db}.API.ZD_TICKET_AUDIT_LOGS_DELTA as delta
        left join {raw_db}.API.ZD_TICKET_AUDIT_LOGS as main
            on delta.id = main.id
        where main.id is null;
    """
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(f"use role {role};")
        cursor.execute(f"use warehouse {warehouse};")
        res = cursor.execute(merge_sql)
    logging.info(f"Load finished, inserted {res.rowcount} rows.")


start_task >> download_manifest >> stage_zendesk >> dbt_build >> end_task
(
    start_task
    >> download_manifest
    >> zd_audits
    >> stage_audits
    >> remove_duplicates
    >> dbt_build
    >> end_task
)
(
    start_task
    >> download_manifest
    >> zd_jira_links
    >> stage_links
    >> remove_duplicates
    >> dbt_build
    >> end_task
)
(
    start_task
    >> download_manifest
    >> zd_metric_events
    >> stage_metric_events
    >> remove_duplicates
    >> dbt_build_metrics
)
