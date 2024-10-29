import logging
from datetime import datetime, timedelta
import os
from airflow import DAG
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.operators.speedcurve import SpeedCurveApiOperator
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name

role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")


def load_delta_table(ti):
    """loads data to speedcurve_delta"""
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    create_table = f"""
        create or replace table {raw_db}.api.speedcurve_delta
        as
        select *
        from {raw_db}.api.speedcurve
        where 1=2;
    """
    copy_query = ti.xcom_pull(task_ids="get_api_data", key="return_value")
    logging.info(f"Loading data into {raw_db}.API.SPEEDCURVE_DELTA...")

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
        insert into {raw_db}.API.SPEEDCURVE
        select d.* exclude(_audit_created_date, _audit_created_by),
               current_timestamp() as _audit_created_date,
               'AIRFLOW' as _audit_created_by
        from {raw_db}.API.SPEEDCURVE_DELTA as d
            left join {raw_db}.API.SPEEDCURVE as h
                on d.test_id = h.test_id
        where h.test_id is null;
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
    "start_date": datetime(2023, 3, 28),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # read_speedcurve_api
    schedule_interval="0 2 * * *" if is_prod() else None,
    tags=["speedcurve", "api"],
    default_args=default_args,
    description="Fetch typeform data and create data models",
    max_active_runs=1,
    catchup=False,
)

get_api_data = SpeedCurveApiOperator(task_id="get_api_data", dag=dag)

load_delta = PythonOperator(
    dag=dag,
    task_id="load_delta_table",
    python_callable=load_delta_table,
    provide_context=True,
)

insert_snowflake = PythonOperator(
    dag=dag,
    task_id="load_api.speedcurve",
    python_callable=insert_into_snowflake,
)

get_api_data >> load_delta >> insert_snowflake
