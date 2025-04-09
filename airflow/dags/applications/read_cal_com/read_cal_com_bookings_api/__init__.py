"""
This DAG loads data to
- raw.api.cal_bookings_v2
"""
from applications.read_cal_com.read_cal_com_bookings_api.utils import config
from datetime import datetime, timedelta
from airflow.decorators import dag, task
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
    dedup_table,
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
table_config = config()


@dag(
    dag_id=get_current_folder_name(),  # read_cal_com_slots_api
    schedule="55 5 * * *" if is_prod() else None,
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

    @task
    def get_data(**kwargs):
        get_calcom_data = CalComV2(
            task_id="get_data",
            dataset=table_config["table_name"],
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
            table_name=table_config["table_name"],
            cols_dict=table_config["main_table_cols"],
            role=role,
            warehouse=warehouse,
            special_cols=special_cols,
        )

        add_new_api_cols(
            ti=ti,
            database=raw_db,
            schema=schema,
            table_name=table_config["table_name"],
            csv_headers_task="get_data",
            csv_headers_xcom_key="csv_headers",
            role=role,
        )

    @task
    def create_delta_table(ti):
        create_table(
            db=raw_db,
            schema=schema,
            table_name=f"{table_config['table_name']}_delta",
            cols_dict=table_config["delta_table_cols"],
            drop_first=True,
            role=role,
            warehouse=warehouse,
            special_cols=special_cols,
        )

        add_new_api_cols(
            ti=ti,
            database=raw_db,
            schema=schema,
            table_name=f"{table_config['table_name']}_delta",
            csv_headers_task="get_data",
            csv_headers_xcom_key="csv_headers",
            role=role,
        )

    @task
    def load_delta(ti):
        load_delta_table(
            task_id="get_data", ti=ti, key="sql_copy", role=role, warehouse=warehouse
        )

    @task
    def dedup_delta():
        dedup_table(
            db=raw_db,
            schema=schema,
            table_name=f"{table_config['table_name']}_delta",
            unique_keys=table_config["unique_keys"],
            order_by="updatedAt",
            role=role,
            warehouse=warehouse,
        )

    @task
    def merge_data():
        insert_delta_data(
            db=raw_db,
            table_name=table_config["table_name"],
            unique_key=table_config["unique_keys"],
            update_ts_col=table_config["update_ts_col"],
            role=role,
            warehouse=warehouse,
            special_cols=special_cols,
            strategy=table_config["delta_merge_strategy"],
        )

    @task
    def drop_delta():
        drop_table(
            db=raw_db, schema=schema,
            table_name=f"{table_config['table_name']}_delta",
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
        >> dedup_delta()
        >> merge_data()
        >> drop_delta()
        >> end_task()
    )


main()
