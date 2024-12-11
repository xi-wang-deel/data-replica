from datetime import datetime, timedelta
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.zendesk_utils import ZendeskApiOperator
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data,
)
import logging
import os


log = logging.getLogger("airflow.task")

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
schema = "api"
table_name = "zd_support_root_cause_records"
delta_cols = {
    "url": "VARCHAR",
    "id": "VARCHAR",
    "name": "VARCHAR",
    "custom_object_key": "VARCHAR",
    "custom_object_fields": "VARCHAR",
    "created_by_user_id": "VARCHAR",
    "updated_by_user_id": "VARCHAR",
    "created_at": "TIMESTAMP_TZ",
    "updated_at": "TIMESTAMP_TZ",
    "external_id": "VARCHAR",
    "extracted_date": "DATE",
}
audit_cols = {
    "_audit_created_date": "TIMESTAMP_TZ",
    "_audit_created_by": "VARCHAR",
}
main_cols = {**delta_cols, **audit_cols}
default_args = {
    "owner": get_owner("ops"),
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
    "params": {
        "updated_at": (datetime.now() - timedelta(days=1)).strftime("%Y-%m-%d"),
    },
}


@dag(
    dag_id=get_current_folder_name(),  # read_zendesk_custom_objects_api
    schedule="@daily" if is_prod() else None,
    start_date=datetime(2024, 9, 2),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Load Zendesk logs",
    tags=["zendesk", "api"],
)
def main():

    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    @task
    def get_data(**kwargs):
        get_zd_logs_data = ZendeskApiOperator(
            task_id="zd_get_data",
            dataset=table_name,
            date=kwargs["params"]["updated_at"],
        )
        return get_zd_logs_data.execute(kwargs)

    @task
    def create_main_table(ti):
        create_table(
            db=raw_db,
            schema=schema,
            table_name=table_name,
            cols_dict=main_cols,
            role=role,
        )

    @task
    def create_delta_table(ti):
        create_table(
            db=raw_db,
            schema=schema,
            table_name=f"{table_name}_delta",
            cols_dict=delta_cols,
            drop_first=True,
            role=role,
        )

    @task
    def load_delta(ti):
        load_delta_table(task_id="get_data", ti=ti, role=role, warehouse=warehouse)

    @task
    def merge_data():
        insert_delta_data(
            db=raw_db,
            table_name=table_name,
            unique_key=["id", "extracted_date"],
            role=role,
            warehouse=warehouse,
        )

    @task
    def drop_delta():
        drop_table(
            db=raw_db,
            schema=schema,
            table_name=f"{table_name}_delta",
            role=role,
            warehouse=warehouse,
        )

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task successfully")

    (
        start_task()
        >> get_data()
        >> [create_main_table(), create_delta_table()]
        >> load_delta()
        >> merge_data()
        >> drop_delta()
        >> end_task()
    )


main()
