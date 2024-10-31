from datetime import datetime, timedelta
import os
from airflow import DAG
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.snowflake_utils import execute_query, load_delta_table, insert_delta_data
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.operators.speedcurve import SpeedCurveApiOperator
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name


raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
table = "speedcurve"


def create_delta(ti):
    """loads data to speedcurve_delta"""
    create_table = f"""
        create or replace table {raw_db}.api.speedcurve_delta
        as
        select * exclude(_audit_created_date, _audit_created_by)
        from {raw_db}.api.speedcurve
        where 1=2;
    """
    execute_query(query=create_table, role=role, warehouse=warehouse)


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

t_create_delta = PythonOperator(
    dag=dag,
    task_id="create_delta_table",
    python_callable=create_delta,
    provide_context=True,
)

load_delta = PythonOperator(
    dag=dag,
    task_id="load_delta_table",
    python_callable=load_delta_table,
    provide_context=True,
    op_kwargs={
        "task_id": "get_api_data",
        "role": role,
        "warehouse": warehouse,
    },
)

insert_snowflake = PythonOperator(
    dag=dag,
    task_id="load_api.speedcurve",
    python_callable=insert_delta_data,
    provide_context=True,
    op_kwargs={
        "db": raw_db,
        "table_name": table,
        "unique_key": "test_id",
        "role": role,
        "warehouse": warehouse,
    },
)

get_api_data >> load_delta >> insert_snowflake
