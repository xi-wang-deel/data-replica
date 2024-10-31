import logging
from datetime import datetime, timedelta
import os
from airflow import DAG
from airflow.operators.python import PythonOperator, BranchPythonOperator
from airflow.utils.trigger_rule import TriggerRule
from dag_owners.owners import get_owner
from deel_custom_packages.utils.snowflake_utils import execute_query, insert_delta_data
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
table_name = "DEEL_COMMUNITIES_BULK_DATA"
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
schema = "API"


def check_manual_run(**ti):
    """Checks if the dag was triggered manually with parameters"""
    config = ti["dag_run"].conf
    logging.info(config)
    if config:
        return "manual_run_get_data"
    else:
        return "scheduled_run_get_data"


def load_delta_table(ti):
    create_table = f"""
        create or replace table {raw_db}.api.DEEL_COMMUNITIES_BULK_DATA_DELTA
        as
        select * exclude(_audit_created_date, _audit_created_by)
        from {raw_db}.api.DEEL_COMMUNITIES_BULK_DATA
        where 1=2;
    """
    copy_query = ti.xcom_pull()
    logging.info(f"Loading data into {raw_db}.API.DEEL_COMMUNITIES_BULK_DATA...")

    execute_query(query=create_table, role=role, warehouse=warehouse)
    execute_query(query=copy_query.split(";"), role=role, warehouse=warehouse)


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
    python_callable=insert_delta_data,
    op_kwargs={
        "db": raw_db,
        "table_name": table_name,
        "unique_key": "document_id",
        "role": role,
        "warehouse": warehouse,
    }
)

check_run_type >> [scheduled_run, manual_run] >> load_delta >> insert_snowflake
