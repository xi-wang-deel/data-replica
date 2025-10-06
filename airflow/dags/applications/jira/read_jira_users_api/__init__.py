"""
read jira users API

This dag gets data from the Jira users API. The API is paginated using a cursor, and the value of the next cursor is
passed for every request. User data is regularly updated but we dont have a date column to use to know if a row changes.
Also, since it is cursor paginated, we don't have a way of knowing the page for users who's details have changed. For
this reason, once a week (Sunday) we truncate the table and populate it afresh.
"""
import os
from datetime import datetime, timedelta
from airflow import DAG
from airflow.models import Variable
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from airflow.operators.python_operator import BranchPythonOperator
from airflow.utils.task_group import TaskGroup
from dag_owners.owners import get_owner
from deel_custom_packages.operators.jira import JiraAdminApiOperator
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data,
    execute_query
)
import logging

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 1, 1),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}


def check_day_of_week_fn(date: str):
    today = datetime.fromisoformat(date)
    logging.info(f"Checking day of week for date: {date}")
    if today.weekday() == 6:
        logging.info("It's Sunday, going to the Sunday workflow")
        return 'sunday_workflow.drop_cursor'
    else:
        logging.info("It's not Sunday, going to the non-Sunday workflow")
        return 'non_sunday_workflow.get_data'


dag = DAG(
    dag_id=get_current_folder_name(),  # read_jira_users_api
    schedule_interval="@daily" if is_prod() else None,
    tags=["api", "jira"],
    default_args=default_args,
    description="Fetch Jira user data via API",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
    on_failure_callback=slack.send_task_failure_alert,
    doc_md=__doc__,
)

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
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
        cursor = ""
    else:
        ti = kwargs['ti']
        sunday_cursor = ti.xcom_pull(task_ids='sunday_workflow.get_data', key='last_known_cursor')
        non_sunday_cursor = ti.xcom_pull(task_ids='non_sunday_workflow.get_data', key='last_known_cursor')
        cursor = sunday_cursor or non_sunday_cursor
    logging.info(f"Setting jira_api_user_cursor variable value to {cursor}")
    Variable.set('jira_api_user_cursor', cursor)


start_task = DummyOperator(task_id='start_task', dag=dag)
end_task = DummyOperator(task_id='end_task', dag=dag)


check_day_of_week = BranchPythonOperator(
    task_id='check_day_of_week',
    python_callable=check_day_of_week_fn,
    op_kwargs={'date': '{{ data_interval_end }}'},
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
        "role": role,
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
        "role": role,
    },
)


workflows = ["sunday_workflow", "non_sunday_workflow"]
workflow_groups = []
for workflow in workflows:
    with TaskGroup(group_id=workflow, dag=dag) as grp:
        get_data = JiraAdminApiOperator(
            task_id="get_data",
            dataset=jira_users_table,
            cursor=cursor,
            execution_timeout=timedelta(minutes=60),
            dag=dag,
        )

        users_load_delta = PythonOperator(
            dag=dag,
            task_id="load_delta",
            python_callable=load_delta_table,
            provide_context=True,
            op_kwargs={"task_id": f"{workflow}.get_data", "role": role, "warehouse": warehouse},
        )

        users_merge_data = PythonOperator(
            dag=dag,
            task_id="merge_data",
            python_callable=insert_delta_data,
            provide_context=True,
            op_kwargs={
                "db": raw_db,
                "table_name": jira_users_table,
                "unique_key": "account_id",
                "role": role,
                "warehouse": warehouse,
            },
        )

        if workflow == "sunday_workflow":
            drop_cursor = PythonOperator(
                dag=dag,
                task_id='drop_cursor',
                python_callable=set_cursor,
                provide_context=True,
                op_kwargs={"drop_cursor": True}
            )
            truncate_target_table = PythonOperator(
                dag=dag,
                task_id="truncate_target_table",
                python_callable=execute_query,
                provide_context=True,
                op_kwargs={
                    "query": f"truncate table {raw_db}.api.{jira_users_table}",
                    "role": role,
                    "warehouse": warehouse,
                },
            )

            drop_cursor >> get_data >> users_load_delta >> truncate_target_table >> users_merge_data

        elif workflow == "non_sunday_workflow":
            get_data >> users_load_delta >> users_merge_data

        workflow_groups.append(grp)


users_drop_delta = PythonOperator(
    dag=dag,
    task_id="drop_delta",
    provide_context=True,
    trigger_rule="one_success",
    python_callable=drop_table,
    op_kwargs={
        "db": raw_db,
        "schema": "api",
        "table_name": f"{jira_users_table}_delta",
        "role": role,
        "warehouse": warehouse,
    },
)

users_set_cursor = PythonOperator(
    dag=dag,
    task_id='users_set_cursor',
    python_callable=set_cursor,
    provide_context=True,
)

(
    start_task
    >> [users_create_table, users_create_delta]
    >> check_day_of_week
    >> workflow_groups
    >> users_drop_delta
    >> users_set_cursor
    >> end_task
)
