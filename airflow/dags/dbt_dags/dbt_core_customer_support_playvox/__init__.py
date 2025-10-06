import os
from datetime import datetime, timedelta
from airflow import DAG
import logging
from airflow.utils.task_group import TaskGroup
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.operators.playvox import PlayvoxOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, download_latest_manifest, dbt_post_execution_callback
from deel_custom_packages.utils.snowflake_utils import (
    check_table_duplicates,
    remove_table_duplicates,
    snowflake_connection,
)
from configs.customer_support import PLAYVOX_TABLE
from deel_custom_packages.utils.airflow_utils import is_prod

"""
To rerun a given ticket set var zendesk_api_rerun_ticket_id.
The ZendeskApiOperator sets an env variable with the copy query.
The variable name is: "zd_copy_{dataset}" .
"""
TARGET_WAREHOUSE = "customer_support"


def check_duplicate_step():
    db = os.getenv("SNOWFLAKE_RAW_DB")
    with snowflake_connection() as con:
        for table, unique_key in PLAYVOX_TABLE.items():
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
    schedule_interval="@hourly" if is_prod() else None,
    tags=["playvox", "api", "dbt", "cs"],
    default_args=default_args,
    description="Fetch playvox data and create data models",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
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

playvox_group = TaskGroup(group_id="playvox", dag=dag)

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

tags = " tag:".join(["playvox"])

dbt_build = DbtCoreOperator(
    dag=dag,
    execution_timeout=timedelta(minutes=60),
    task_id="dbt_build",
    dbt_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG} --target {TARGET_WAREHOUSE}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)

remove_duplicates = PythonOperator(
    dag=dag, task_id="remove_duplicates", python_callable=check_duplicate_step
)

(
    start_task
    >> download_manifest
    >> call_playvox
    >> stage_playvox
    >> remove_duplicates
    >> dbt_build
    >> end_task
)
