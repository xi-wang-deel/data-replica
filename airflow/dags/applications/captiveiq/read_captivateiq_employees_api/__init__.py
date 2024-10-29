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
employee_delta_cols = {
    "id": "varchar",
    "object": "varchar",
    "start_date": "date",
    "end_date": "date",
    "data": "varchar",
}
airflow_audit_cols = {
    "_audit_created_date": "timestamp_tz",
    "_audit_created_by": "varchar",
}
employee_cols = {**employee_delta_cols, **airflow_audit_cols}
table_name = "captivateiq_employees"


@dag(
    dag_id=get_current_folder_name(),  # read_captivateiq_employees_api
    schedule_interval="0 0 5 * *" if is_prod() else None,
    tags=["api", "captivateiq"],
    default_args=default_args,
    description="Fetch Captivate IQ employees data",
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
    def create_main_table():
        create_table(
            db=raw_db,
            schema="api",
            table_name=table_name,
            cols_dict=employee_cols,
            drop_first=True,
            role=role,
        )

    @task
    def create_delta_table():
        create_table(
            db=raw_db,
            schema="api",
            table_name=f"{table_name}_delta",
            cols_dict=employee_delta_cols,
            drop_first=True,
            role=role,
        )

    @task
    def load_delta(ti):
        load_delta_table(task_id="get_data", ti=ti, role=role, warehouse=warehouse)

    @task
    def merge_data():
        insert_delta_data(db=raw_db, table_name=table_name, unique_key="id", role=role, warehouse=warehouse)

    @task
    def drop_delta():
        drop_table(db=raw_db, schema="api", table_name=f"{table_name}_delta", role=role, warehouse=warehouse)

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
