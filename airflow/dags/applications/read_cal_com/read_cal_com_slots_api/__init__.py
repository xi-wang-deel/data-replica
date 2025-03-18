"""
This DAG loads data to
- raw.api.cal_users
- raw.api.cal_user_event_types
- raw.api.cal_group_event_types
- raw.api.cal_slots
- raw.api.cal_bookings_v2
"""
from applications.read_cal_com.read_cal_com_slots_api.utils import configs
from datetime import datetime, timedelta
from airflow.decorators import dag, task, task_group
from airflow.utils.helpers import chain
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.calcom import CalComV2
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data,
    add_new_api_cols,
)
import logging
import os


log = logging.getLogger("airflow.task")

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = "LOADING" if is_prod() else "DEV"
schema = "api"
default_args = {
    "owner": get_owner("data_platform"),
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
    "params": {
        "start_date": None,
        "end_date": None,
        "backfill": False,
    },
}
special_cols = ["start"]

airflow_audit_cols = {
    "_audit_created_date": "timestamp_tz",
    "_audit_created_by": "varchar",
}


@dag(
    dag_id=get_current_folder_name(),  # read_cal_com_slots_api
    schedule="55 0,12 * * *" if is_prod() else None,
    start_date=datetime(2024, 9, 2),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Loads data from CalCom API slots to Snowflake",
    doc_md=__doc__,
    tags=["ingestion", "api", "cal"],

)
def main():

    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    @task_group
    def extract_load(
        table_name: str,
        unique_keys: list,
        main_table_cols: dict,
        delta_table_cols: dict,
    ):

        @task
        def get_data(table_name, **kwargs):
            get_calcom_data = CalComV2(
                task_id="get_data",
                dataset=table_name,
                start_date=kwargs["params"]["start_date"] or kwargs["data_interval_start"],
                end_date=kwargs["params"]["end_date"] or kwargs["data_interval_end"],
                backfill=kwargs["params"]["backfill"],
            )
            return get_calcom_data.execute(kwargs)

        @task
        def create_main_table(ti):
            create_table(
                db=raw_db,
                schema=schema,
                table_name=table_name,
                cols_dict=main_table_cols,
                role=role,
                warehouse=warehouse,
                special_cols=special_cols,
            )

            add_new_api_cols(
                ti=ti,
                database=raw_db,
                schema=schema,
                table_name=table_name,
                csv_headers_task=f"load_{table_name}.get_data",
                csv_headers_xcom_key="csv_headers",
                role=role,
            )

        @task
        def create_delta_table(ti):
            create_table(
                db=raw_db,
                schema=schema,
                table_name=f"{table_name}_delta",
                cols_dict=delta_table_cols,
                drop_first=True,
                role=role,
                warehouse=warehouse,
                special_cols=special_cols,
            )

            add_new_api_cols(
                ti=ti,
                database=raw_db,
                schema=schema,
                table_name=f"{table_name}_delta",
                csv_headers_task=f"load_{table_name}.get_data",
                csv_headers_xcom_key="csv_headers",
                role=role,
            )

        @task
        def load_delta(ti):
            load_delta_table(
                task_id=f"load_{table_name}.get_data", ti=ti, key="sql_copy", role=role, warehouse=warehouse
            )

        @task
        def merge_data():
            insert_delta_data(
                db=raw_db,
                table_name=table_name,
                unique_key=unique_keys,
                role=role,
                warehouse=warehouse,
            )

        @task
        def drop_delta():
            drop_table(db=raw_db, schema=schema, table_name=f"{table_name}_delta", role=role, warehouse=warehouse)

        (
            get_data(table_name=table_name)
            >> [create_main_table(), create_delta_table()]
            >> load_delta()
            >> merge_data()
            >> drop_delta()
        )

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task successfully")

    users_and_group_events_tasks = []
    user_events_tasks = []
    slots_tasks = []
    bookings_tasks = []
    for config in configs():
        table_name = config["table_name"]
        if table_name == "cal_users" or table_name == "cal_group_event_types":
            group = extract_load.override(group_id=f"load_{table_name}")(**config)
            users_and_group_events_tasks.append(group)
        elif table_name == "cal_user_event_types":
            user_event_types = extract_load.override(group_id=f"load_{table_name}")(**config)
            user_events_tasks.append(user_event_types)
        elif table_name == "cal_slots":
            slots = extract_load.override(group_id=f"load_{table_name}")(**config)
            slots_tasks.append(slots)
        elif table_name == "cal_bookings_v2":
            bookings = extract_load.override(group_id=f"load_{table_name}")(**config)
            bookings_tasks.append(bookings)

    chain(
        start_task(),
        *users_and_group_events_tasks,
        *user_events_tasks,
        *slots_tasks,
        end_task()
    )

    chain(
        start_task(),
        *bookings_tasks,
        end_task()
    )


main()
