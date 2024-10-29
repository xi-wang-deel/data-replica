import logging
from datetime import datetime, timedelta
import os
from airflow import DAG
from airflow.operators.python import PythonOperator, BranchPythonOperator
from airflow.utils.trigger_rule import TriggerRule
from dag_owners.owners import get_owner
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.operators.deel_communities import DeelCommunitiesOperator
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name

#  For Manual Runs use a dict like the one below:
# {
#     "from_date": "YYYY-MM-DD HH:MM",
#     "to_date": "YYYY-MM-DD HH:MM"
# }
# The hour part can be omitted

role = "LOADER" if is_prod() else "DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")


def check_manual_run(**ti):
    """Checks if the dag was triggered manually with parameters"""
    config = ti["dag_run"].conf
    logging.info(config)
    if config:
        return "manual_run_get_data"
    else:
        return "scheduled_run_get_data"


def load_delta_table(ti):
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    create_table = f"""
        create or replace table {raw_db}.api.DEEL_COMMUNITIES_BULK_DATA_DELTA
        as
        select *
        from {raw_db}.api.DEEL_COMMUNITIES_BULK_DATA
        where 1=2;
    """
    copy_query = ti.xcom_pull()
    logging.info(f"Loading data into {raw_db}.API.DEEL_COMMUNITIES_BULK_DATA...")

    with snowflake_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(f"use role {role};")
        cursor.execute(f"use warehouse {warehouse};")
        cursor.execute(create_table)
        for statement in copy_query.split(";"):
            cursor.execute(statement)
    logging.info(copy_query)


def insert_into_snowflake():
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    merge_sql = f"""
        insert into {raw_db}.API.DEEL_COMMUNITIES_BULK_DATA
        select d.* exclude(_audit_created_date, _audit_created_by),
               current_timestamp() as _audit_created_date,
               'AIRFLOW' as _audit_created_by
        from {raw_db}.API.DEEL_COMMUNITIES_BULK_DATA_DELTA as d
            left join {raw_db}.API.DEEL_COMMUNITIES_BULK_DATA as h
                on d.document_id = h.document_id
        where h.document_id is null;
    """
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(f"use role {role};")
        cursor.execute(f"use warehouse {warehouse};")
        res = cursor.execute(merge_sql)
    logging.info(f"Load finished, inserted {res.rowcount} rows.")


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2023, 10, 25),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id=get_current_folder_name(),
    schedule_interval="@daily" if is_prod() else None,
    tags=["deel_communities", "api", "events"],
    default_args=default_args,
    description="Gets events from Deel communities API on Atlas",
    max_active_runs=1,
    catchup=False,
)

check_run_type = BranchPythonOperator(
    dag=dag,
    task_id="check_run_type",
    python_callable=check_manual_run,
    provide_context=True,
)

scheduled_run = DeelCommunitiesOperator(
    dag=dag,
    task_id="scheduled_run_get_data",
    from_date="{{ data_interval_start }}",
    to_date="{{ data_interval_end }}",
)

manual_run = DeelCommunitiesOperator(
    dag=dag,
    task_id="manual_run_get_data",
    from_date="{{ dag_run.conf['from_date'] }}",
    to_date="{{ dag_run.conf['to_date'] }}",
)

load_delta = PythonOperator(
    dag=dag,
    task_id="load_delta_table",
    python_callable=load_delta_table,
    provide_context=True,
    trigger_rule=TriggerRule.ALL_DONE,
)

insert_snowflake = PythonOperator(
    dag=dag,
    task_id="load_api_snowflake_table",
    python_callable=insert_into_snowflake,
)

check_run_type >> [scheduled_run, manual_run] >> load_delta >> insert_snowflake
