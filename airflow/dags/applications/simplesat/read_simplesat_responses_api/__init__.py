from datetime import datetime, timedelta
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.operators.simplesat import SimplesatApiOperator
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
import pendulum
from deel_custom_packages.utils.airflow_utils import is_prod


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 5, 1),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "params": {
        "start_date": pendulum.today(tz="UTC").subtract(days=1).strftime("%Y-%m-%d"),
        "end_date": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
        "wait_time_seconds": 30,
        "max_api_retry": 5,
    },
}


raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
responses_delta_cols = {
    "id": "bigint not null primary key",
    "survey": "varchar",
    "tags": "varchar",
    "created": "timestamp_tz",
    "modified": "timestamp_tz",
    "ticket": "varchar",
    "team_members": "varchar",
    "customer": "varchar",
    "answers": "varchar",
}
airflow_audit_cols = {
    "_audit_created_date": "timestamp_tz",
    "_audit_created_by": "varchar",
}
responses_cols = {**responses_delta_cols, **airflow_audit_cols}
responses_table = "simplesat_responses"


@dag(
    dag_id=get_current_folder_name(),  # read_simplesat_responses_api
    schedule_interval="@daily" if is_prod() else None,
    tags=["api", "simplesat"],
    default_args=default_args,
    description="Fetch Simplesat responses via API",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
)
def read_simplesat_responses():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        logging.info("starting task")

    @task
    def get_data(**kwargs):
        get_simplesat_data = SimplesatApiOperator(
            task_id="get_data",
            dataset=responses_table,
            start_date=kwargs["params"]["start_date"],
            end_date=kwargs["params"]["end_date"],
            on_failure_callback=slack.send_task_failure_alert,
        )
        return get_simplesat_data.execute({})

    @task
    def create_main_table():
        create_table(
            db=raw_db,
            schema="api",
            table_name=responses_table,
            cols_dict=responses_cols,
        )

    @task
    def create_delta_table():
        create_table(
            db=raw_db,
            schema="api",
            table_name=f"{responses_table}_delta",
            cols_dict=responses_delta_cols,
            drop_first=True,
        )

    @task
    def load_delta(ti):
        load_delta_table(task_id="get_data", ti=ti)

    @task
    def merge_data():
        insert_delta_data(db=raw_db, table_name=responses_table, unique_key="id")

    @task
    def drop_delta():
        drop_table(db=raw_db, schema="api", table_name=f"{responses_table}_delta")

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        logging.info("ending task successfully")

    (
        start_task()
        >> [get_data(), create_main_table(), create_delta_table()]
        >> load_delta()
        >> merge_data()
        >> drop_delta()
        >> end_task()
    )


read_simplesat_responses()
