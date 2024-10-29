from datetime import datetime, timedelta
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.operators.captivateiq import CaptivateiqOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data,
    add_new_api_cols
)
import logging
import os
from deel_custom_packages.utils.airflow_utils import is_prod


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 7, 1),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}


raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
schema = "api"
assumptions_delta_cols = {
    "id": "varchar",
    "object": "varchar",
    "employee": "varchar",
    "display_value": "varchar",
    "period_group": "varchar",
    "start_date": "date",
    "end_date": "date",
    "payout_currency": "varchar",
    "hierarchy_group_override": "varchar",
    "payout_date_override": "varchar",
    "created_at": "timestamp_tz",
    "updated_at": "timestamp_tz",
    "data": "varchar",
}
airflow_audit_cols = {
    "_audit_created_date": "timestamp_tz",
    "_audit_created_by": "varchar",
}
assumptions_cols = {**assumptions_delta_cols, **airflow_audit_cols}
table_name = "captivateiq_assumptions"


@dag(
    dag_id=get_current_folder_name(),  # read_captivateiq_assumptions_api
    schedule_interval="0 0 5 * *" if is_prod() else None,
    tags=["api", "captivateiq"],
    default_args=default_args,
    description="Fetch Captivate IQ assumptions data",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        logging.info("starting task")

    get_data = CaptivateiqOperator(
        task_id="get_data",
        dataset=table_name,
        on_failure_callback=slack.send_task_failure_alert,
    )

    @task
    def create_main_table(ti):
        create_table(
            db=raw_db,
            schema=schema,
            table_name=table_name,
            cols_dict=assumptions_cols,
            drop_first=True,
            role=role,
        )

        add_new_api_cols(
            ti=ti,
            database=raw_db,
            schema=schema,
            table_name=table_name,
            csv_headers_task="get_data",
            csv_headers_xcom_key="csv_headers",
            role=role,
        )

    @task
    def create_delta_table(ti):
        create_table(
            db=raw_db,
            schema=schema,
            table_name=f"{table_name}_delta",
            cols_dict=assumptions_delta_cols,
            drop_first=True,
            role=role,
        )

        add_new_api_cols(
            ti=ti,
            database=raw_db,
            schema=schema,
            table_name=f"{table_name}_delta",
            csv_headers_task="get_data",
            csv_headers_xcom_key="csv_headers",
            role=role,
        )

    @task
    def load_delta(ti):
        load_delta_table(task_id="get_data", ti=ti, key="sql_copy", role=role, warehouse=warehouse)

    @task
    def merge_data():
        insert_delta_data(db=raw_db, table_name=table_name, unique_key="id", role=role, warehouse=warehouse)

    @task
    def drop_delta():
        drop_table(db=raw_db, schema=schema, table_name=f"{table_name}_delta", role=role, warehouse=warehouse)

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        logging.info("ending task successfully")

    (
        start_task()
        >> get_data
        >> [create_main_table(), create_delta_table()]
        >> load_delta()
        >> merge_data()
        >> drop_delta()
        >> end_task()
    )


main()
