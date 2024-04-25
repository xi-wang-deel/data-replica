import os
from datetime import datetime, timedelta
from airflow import DAG
import logging
from airflow.utils.task_group import TaskGroup
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator
# from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from fivetran_provider_async.operators import FivetranOperator

from deel_custom_packages.operators.zendesk_utils import ZendeskApiOperator
from deel_custom_packages.operators.playvox import PlayvoxOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    send_task_failure_alert,
    send_dbt_failure_alert,
)
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.snowflake_utils import (
    check_table_duplicates,
    remove_table_duplicates,
    snowflake_connection,
    create_table,
    drop_table,
)
from configs.customer_support import TABLES
from deel_custom_packages.operators.custom_snowflake_op import CustomSnowflakeOperator

"""
To rerun a given ticket set var zendesk_api_rerun_ticket_id.
The ZendeskApiOperator sets an env variable with the copy query.
The variable name is: "zd_copy_{dataset}" .
"""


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
    "depends_on_past": False,
    "start_date": datetime(2021, 9, 21),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_core_customer_support
    schedule_interval="*/30 * * * *",
    tags=["zendesk", "playvox", "fivetran", "api", "dbt"],
    default_args=default_args,
    description="Fetch zendesk and playvox data and create data models",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
)

zd_audit_group = TaskGroup(group_id="zd_audits", dag=dag)
zd_link_group = TaskGroup(group_id="zd_links", dag=dag)
playvox_group = TaskGroup(group_id="playvox", dag=dag)
zd_metric_events_group = TaskGroup(group_id="zd_metric_events", dag=dag)

stage_zendesk = FivetranOperator(
    task_id="stage_zendesk",
    fivetran_conn_id="fivetran_conn",
    connector_id="peach_dispatched",
    execution_timeout=timedelta(minutes=60),
    poll_frequency=60,
    dag=dag,
    on_failure_callback=send_task_failure_alert,
    deferrable=False,
)


zd_audits = ZendeskApiOperator(
    task_id="fetch_audit_history",
    dataset="audits",
    execution_timeout=timedelta(minutes=60),
    task_group=zd_audit_group,
    dag=dag,
)

# stage_audits = SnowflakeOperator(
#     task_id="stage_audits_api",
#     snowflake_conn_id="snowflake_load_conn",
#     sql="{{ task_instance.xcom_pull(task_ids='zd_audits.fetch_audit_history') }}",
#     execution_timeout=timedelta(minutes=60),
#     task_group=zd_audit_group,
#     dag=dag,
# )

stage_audits = CustomSnowflakeOperator(
    task_id="stage_audits_api",
    script_type="xcom",
    sql="zd_audits.fetch_audit_history",
    task_group=zd_audit_group,
    execution_timeout=timedelta(minutes=60),
    dag=dag,
)


zd_jira_links = ZendeskApiOperator(
    task_id="fetch_jira_links",
    execution_timeout=timedelta(minutes=60),
    dataset="jira_links",
    task_group=zd_link_group,
    dag=dag,
)

# stage_links = SnowflakeOperator(
#     task_id="stage_links_api",
#     execution_timeout=timedelta(minutes=60),
#     snowflake_conn_id="snowflake_load_conn",
#     sql="{{ task_instance.xcom_pull(task_ids='zd_links.fetch_jira_links') }}",
#     task_group=zd_link_group,
#     dag=dag,
# )

stage_links = CustomSnowflakeOperator(
    task_id="stage_links_api",
    script_type="xcom",
    sql="zd_links.fetch_jira_links",
    task_group=zd_link_group,
    execution_timeout=timedelta(minutes=60),
    dag=dag,
)


zd_metric_events = ZendeskApiOperator(
    task_id="fetch_metric_events",
    execution_timeout=timedelta(minutes=60),
    dataset="metric_events",
    task_group=zd_metric_events_group,
    dag=dag,
)

# stage_metric_events = SnowflakeOperator(
#     task_id="stage_metric_events",
#     execution_timeout=timedelta(minutes=60),
#     snowflake_conn_id="snowflake_load_conn",
#     sql="{{ task_instance.xcom_pull(task_ids='zd_metric_events.fetch_metric_events') "
#     "}}",
#     task_group=zd_metric_events_group,
#     dag=dag,
# )

stage_metric_events = CustomSnowflakeOperator(
    task_id="stage_metric_events",
    script_type="xcom",
    sql="zd_metric_events.fetch_metric_events",
    task_group=zd_metric_events_group,
    execution_timeout=timedelta(minutes=60),
    dag=dag,
)

call_playvox = PlayvoxOperator(
    execution_timeout=timedelta(minutes=60),
    task_id="fetch_playvox_data",
    task_group=playvox_group,
    dag=dag,
)

# stage_playvox = SnowflakeOperator(
#     task_id="stage_playvox_data",
#     execution_timeout=timedelta(minutes=60),
#     snowflake_conn_id="snowflake_load_conn",
#     sql="{{ task_instance.xcom_pull(task_ids='playvox.fetch_playvox_data') }}",
#     task_group=playvox_group,
#     dag=dag,
# )

stage_playvox = CustomSnowflakeOperator(
    task_id="stage_playvox_data",
    script_type="xcom",
    sql="playvox.fetch_playvox_data",
    task_group=playvox_group,
    execution_timeout=timedelta(minutes=60),
    dag=dag,
)

tags = " tag:".join(
    ["zendesk_support", "zendesk_api_audits", "zendesk_api_links", "playvox"]
)

dbt_build = BashOperator(
    dag=dag,
    execution_timeout=timedelta(minutes=60),
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

dbt_build_metrics = BashOperator(
    dag=dag,
    execution_timeout=timedelta(minutes=60),
    task_group=zd_metric_events_group,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:zendesk_metric_events {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

remove_duplicates = PythonOperator(
    dag=dag, task_id="remove_duplicates", python_callable=check_duplicate_step
)

audit_logs_delta_cols = {
    "created_at": "TIMESTAMP_TZ",
    "actor_id": "BIGINT",
    "action": "VARCHAR",
    "id": "BIGINT",
    "change_description": "VARCHAR",
    "ip_address": "VARCHAR",
    "source_label": "VARCHAR",
    "url": "VARCHAR",
    "source_type": "VARCHAR",
    "action_label": "VARCHAR",
    "source_id": "BIGINT",
    "actor_name": "VARCHAR",
}
audit_cols = {
    "_audit_created_date": "TIMESTAMP_TZ",
    "_audit_created_by": "VARCHAR",
}
audit_logs_cols = {**audit_logs_delta_cols, **audit_cols}
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")


def load_delta(ti):
    copy_query = ti.xcom_pull(task_ids="zd_logs_get_data", key="return_value")
    logging.info(f"Loading data into {raw_db}.API.ZD_TICKET_AUDIT_LOGS_DELTA...")

    with snowflake_connection() as conn:
        cursor = conn.cursor()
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
        res = cursor.execute(merge_sql)
    logging.info(f"Load finished, inserted {res.rowcount} rows.")


zd_logs_get_data = ZendeskApiOperator(
    task_id="zd_logs_get_data",
    execution_timeout=timedelta(minutes=60),
    dataset="audit_logs",
    dag=dag,
)
zd_logs_create_table = PythonOperator(
    dag=dag,
    task_id="zd_logs_create_table",
    provide_context=True,
    python_callable=create_table,
    op_kwargs={
        "db": raw_db,
        "schema": "api",
        "table_name": "zd_ticket_audit_logs",
        "cols_dict": audit_logs_cols,
    },
)
zd_logs_create_delta = PythonOperator(
    dag=dag,
    task_id="zd_logs_create_delta",
    provide_context=True,
    python_callable=create_table,
    op_kwargs={
        "db": raw_db,
        "schema": "api",
        "table_name": "zd_ticket_audit_logs_delta",
        "cols_dict": audit_logs_delta_cols,
    },
)
zd_logs_load_delta = PythonOperator(
    dag=dag,
    task_id="zd_logs_load_delta",
    python_callable=load_delta,
)
zd_logs_merge_data = PythonOperator(
    dag=dag,
    task_id="zd_logs_merge_data",
    python_callable=merge_data,
)
zd_logs_drop_delta = PythonOperator(
    dag=dag,
    task_id="zd_logs_drop_delta",
    provide_context=True,
    python_callable=drop_table,
    op_kwargs={
        "db": raw_db,
        "schema": "api",
        "table_name": "zd_ticket_audit_logs_delta",
    },
)
stage_zendesk >> dbt_build
zd_audits >> stage_audits >> remove_duplicates >> dbt_build
zd_jira_links >> stage_links >> remove_duplicates >> dbt_build
zd_metric_events >> stage_metric_events >> remove_duplicates >> dbt_build_metrics
call_playvox >> stage_playvox >> remove_duplicates >> dbt_build
(
    [zd_logs_get_data, zd_logs_create_delta]
    >> zd_logs_load_delta
    >> zd_logs_merge_data
    >> zd_logs_drop_delta
)
zd_logs_create_table >> zd_logs_merge_data >> zd_logs_drop_delta
