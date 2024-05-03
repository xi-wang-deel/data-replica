import os
from datetime import datetime, timedelta
from airflow import DAG
from airflow.models import Variable
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from airflow.operators.python_operator import BranchPythonOperator
from deel_custom_packages.operators.jira import JiraApiOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    send_task_failure_alert,
)
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data,
    execute_query
)
import logging

default_args = {
    "owner": "Martin",
    "depends_on_past": False,
    "start_date": datetime(2024, 1, 1),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}


def check_day_of_week_fn():
    today = datetime.datetime.today()
    if today.weekday() == 6:
        return 'sunday'
    else:
        return 'not_sunday'


dag = DAG(
    dag_id=get_current_folder_name(),  # read_jira_users_api
    schedule_interval="@daily",
    tags=["api", "jira"],
    default_args=default_args,
    description="Fetch Jira user data via API",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
)

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
delta_cols = {
    "ACCOUNT_ID": "VARCHAR NOT NULL PRIMARY KEY",
    "NAME": "VARCHAR",
    "EMAIL": "VARCHAR",
    "PRODUCT_ACCESS": "VARIANT",
    "ACCOUNT_TYPE": "VARCHAR",
    "ACCESS_BILLABLE": "BOOLEAN",
    "ACCOUNT_STATUS": "VARCHAR",
    "LAST_ACTIVE": "VARCHAR",
    "PICTURE": "VARCHAR",
    "LINKS": "VARIANT",
}
airflow_audit_cols = {
    "_audit_created_date": "TIMESTAMP_TZ",
    "_audit_created_by": "VARCHAR",
}
jira_user_table_cols = {**delta_cols, **airflow_audit_cols}
jira_users_table = "jira_users"
cursor = Variable.get("jira_api_user_cursor", None)


def set_cursor(drop_cursor: bool = False, **kwargs):
    """
    Pulls new cursor value and sets it as an Airflow variable
    """
    if drop_cursor:
        cursor = None
    else:
        ti = kwargs['ti']
        cursor = ti.xcom_pull(task_ids='get_data', key='last_known_cursor')
    logging.info(f"Setting jira_api_user_cursor variable value to {cursor}")
    Variable.set('jira_api_user_cursor', cursor)


start_task = DummyOperator(task_id='start_task', dag=dag)
end_task = DummyOperator(task_id='end_task', dag=dag)
sunday = DummyOperator(task_id='sunday', dag=dag)
not_sunday = DummyOperator(task_id='not_sunday', dag=dag)


check_day_of_week = BranchPythonOperator(
    task_id='check_day_of_week',
    python_callable=check_day_of_week_fn,
)

drop_cursor = PythonOperator(
    dag=dag,
    task_id='drop_cursor',
    python_callable=set_cursor,
    provide_context=True,
    op_kwargs={"drop_cursor": True}
)

get_data = JiraApiOperator(
    task_id="get_data",
    trigger_rule="one_success",
    dataset=jira_users_table,
    cursor=cursor,
    execution_timeout=timedelta(minutes=60),
    dag=dag,
    on_failure_callback=send_task_failure_alert,
)

users_create_table = PythonOperator(
    dag=dag,
    task_id="create_table",
    provide_context=True,
    python_callable=create_table,
    op_kwargs={
        "db": raw_db,
        "schema": "api",
        "table_name": jira_users_table,
        "cols_dict": jira_user_table_cols,
    },
)

users_create_delta = PythonOperator(
    dag=dag,
    task_id="create_delta",
    provide_context=True,
    python_callable=create_table,
    op_kwargs={
        "db": raw_db,
        "schema": "api",
        "table_name": f"{jira_users_table}_delta",
        "cols_dict": delta_cols,
        "drop_first": True,
    },
)

users_load_delta = PythonOperator(
    dag=dag,
    task_id="load_delta",
    python_callable=load_delta_table,
    provide_context=True,
    op_kwargs={"task_id": "get_data"},
)

truncate_target_table = PythonOperator(
    dag=dag,
    task_id="truncate_target_table",
    python_callable=execute_query,
    provide_context=True,
    op_args={f"truncate table {raw_db}.api.{jira_users_table}"},
)

users_merge_data = PythonOperator(
    dag=dag,
    trigger_rule="one_success",
    task_id="merge_data",
    python_callable=insert_delta_data,
    provide_context=True,
    op_kwargs={"db": raw_db, "table_name": jira_users_table, "unique_key": "account_id"},
)

users_drop_delta = PythonOperator(
    dag=dag,
    task_id="drop_delta",
    provide_context=True,
    python_callable=drop_table,
    op_kwargs={"db": raw_db, "schema": "api", "table_name": f"{jira_users_table}_delta"},
)

users_set_cursor = PythonOperator(
    dag=dag,
    task_id='users_set_cursor',
    python_callable=set_cursor,
    provide_context=True,
)

start_task >> users_create_table >> check_day_of_week >> [sunday, not_sunday]
not_sunday >> get_data >> users_create_delta >> users_load_delta >> users_merge_data
sunday >> drop_cursor >> get_data >> users_create_delta >> users_load_delta >> truncate_target_table >> users_merge_data
users_merge_data >> users_drop_delta >> users_set_cursor >> end_task
