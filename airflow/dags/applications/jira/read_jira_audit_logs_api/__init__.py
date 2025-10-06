import os
from datetime import datetime, timedelta
from airflow import DAG
from airflow.models import Variable
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.operators.jira import JiraApiOperator
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data
)


def set_start_and_schedule(backfill_variable: str) -> dict:
    """
    Checks the existance of a backfill start date variable. If it exists
        - sets the set the dag `start_date` to the variable
        - sets `backfill` to True
        - sets the `schedule_interval` to `@monthly`

    If the variable does not have a value (is empty)
        - sets the `start_date` to the beginning of the month
        - sets `backfill` to False.
        - sets the `schedule_interval` to `@daily`

    Returns these three values in a dictionary.
    """
    current_date = datetime.utcnow()
    start_date = datetime(current_date.year, current_date.month, 1).strftime("%Y-%m-%d")
    schedule_interval = "@daily" if is_prod() else None
    backfill = False

    if Variable.get(backfill_variable):
        schedule_interval = "@monthly" if is_prod() else None
        backfill = True
        start_date = Variable.get(backfill_variable)

    return {"start_date": start_date, "backfill": backfill, "schedule_interval": schedule_interval}


dag_params = set_start_and_schedule("jira_api_bf_audit_logs_start_dt")

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": dag_params["start_date"],
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # read_jira_audit_logs_api
    schedule_interval=dag_params["schedule_interval"],
    tags=["api", "jira", "backfill"],
    default_args=default_args,
    description="Fetch Jira data via API",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=True,
)

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
audit_logs_delta_cols = {
    "ID": "BIGINT NOT NULL PRIMARY KEY",
    "REMOTEADDRESS": "VARCHAR",
    "OBJECTITEM": "VARIANT",
    "AUTHORKEY": "VARCHAR",
    "CATEGORY": "VARCHAR",
    "ASSOCIATEDITEMS": "VARIANT",
    "EVENTSOURCE": "VARCHAR",
    "CHANGEDVALUES": "VARIANT",
    "SUMMARY": "VARCHAR",
    "CREATED": "TIMESTAMP_TZ",
    "AUTHORACCOUNTID": "VARCHAR",
    "DESCRIPTION": "VARCHAR",
}
airflow_audit_cols = {
    "_audit_created_date": "TIMESTAMP_TZ",
    "_audit_created_by": "VARCHAR",
}
audit_logs_cols = {**audit_logs_delta_cols, **airflow_audit_cols}
audit_logs_table = "jira_audit_logs"

start_task = DummyOperator(task_id='start_task', dag=dag)
end_task = DummyOperator(task_id='end_task', dag=dag)

audit_logs_get_data = JiraApiOperator(
    task_id="audit_logs_get_data",
    dataset="jira_audit_logs",
    backfill=dag_params["backfill"],
    execution_timeout=timedelta(minutes=60),
    dag=dag,
    on_failure_callback=slack.send_task_failure_alert,
)

audit_logs_create_table = PythonOperator(
    dag=dag,
    task_id="audit_logs_create_table",
    provide_context=True,
    python_callable=create_table,
    op_kwargs={
        "db": raw_db,
        "schema": "api",
        "table_name": audit_logs_table,
        "cols_dict": audit_logs_cols,
        "role": role,
        "warehouse": warehouse,
    }
)

audit_logs_create_delta = PythonOperator(
    dag=dag,
    task_id="audit_logs_create_delta",
    provide_context=True,
    python_callable=create_table,
    op_kwargs={
        "db": raw_db,
        "schema": "api",
        "table_name": f"{audit_logs_table}_delta",
        "cols_dict": audit_logs_delta_cols,
        "drop_first": True,
        "role": role,
        "warehouse": warehouse,
    }
)

audit_logs_load_delta = PythonOperator(
    dag=dag,
    task_id="audit_logs_load_delta",
    python_callable=load_delta_table,
    provide_context=True,
    op_kwargs={"task_id": "audit_logs_get_data", "role": role, "warehouse": warehouse},
)

audit_logs_merge_data = PythonOperator(
    dag=dag,
    task_id="audit_logs_merge_data",
    python_callable=insert_delta_data,
    provide_context=True,
    op_kwargs={"db": raw_db, "table_name": audit_logs_table, "unique_key": "id", "role": role, "warehouse": warehouse},
)

audit_logs_drop_delta = PythonOperator(
    dag=dag,
    task_id="audit_logs_drop_delta",
    provide_context=True,
    python_callable=drop_table,
    op_kwargs={
        "db": raw_db,
        "schema": "api",
        "table_name": f"{audit_logs_table}_delta",
        "role": role,
        "warehouse": warehouse,
    },
)

start_task >> [
    audit_logs_get_data, audit_logs_create_delta
    ] >> audit_logs_load_delta >> audit_logs_merge_data >> audit_logs_drop_delta >> end_task
start_task >> audit_logs_create_table >> audit_logs_merge_data >> audit_logs_drop_delta >> end_task
