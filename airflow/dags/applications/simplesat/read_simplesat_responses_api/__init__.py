from datetime import datetime, timedelta
from airflow.decorators import dag, task
from airflow.models import Variable
from deel_custom_packages.operators.simplesat import SimplesatApiOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    send_task_failure_alert,
)
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data
)
import logging
import os


def set_start_and_schedule(backfill_variable: str) -> dict:
    """
    Checks the existance of a backfill start date variable. If it exists
        - sets the set the dag `start_date` to the variable
        - sets `backfill` to True
        - sets the `schedule_interval` to `@monthly`

    If the variable does not have a value (is empty)
        - sets the `start_date` to the beginning of the month
        - sets `backfill` to False.
        - sets the `schedule_interval` to `@daily`

    Returns these three values in a dictionary.
    """
    current_date = datetime.utcnow()
    start_date = datetime(current_date.year, current_date.month, 1).strftime("%Y-%m-%d")
    schedule_interval = "@daily"
    backfill = False

    if Variable.get(backfill_variable):
        schedule_interval = "@monthly"
        backfill = True
        start_date = Variable.get(backfill_variable)

    return {"start_date": start_date, "backfill": backfill, "schedule_interval": schedule_interval}


dag_params = set_start_and_schedule("simplesat_api_bf_responses_start_dt")

default_args = {
    "owner": "Martin",
    "depends_on_past": True,
    "start_date": dag_params["start_date"],
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}


raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
responses_delta_cols = {
    "id": "bigint not null primary key",
    "survey": "variant",
    "tags": "variant",
    "created": "timestamp_tz",
    "modified": "timestamp_tz",
    "ticket": "variant",
    "team_members": "variant",
    "customer": "variant",
    "answers": "variant",
}
airflow_audit_cols = {
    "_audit_created_date": "timestamp_tz",
    "_audit_created_by": "varchar",
}
responses_cols = {**responses_delta_cols, **airflow_audit_cols}
responses_table = "simplesat_responses"


@dag(
    dag_id=get_current_folder_name(),  # read_simplesat_responses_api
    schedule_interval=dag_params["schedule_interval"],
    tags=["api", "simplesat", "backfill"],
    default_args=default_args,
    description="Fetch Simplesat responses via API",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=True,
)
def read_simplesat_responses():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        logging.info("starting task")

    get_data = SimplesatApiOperator(
        task_id="get_data",
        dataset=responses_table,
        backfill=dag_params["backfill"],
        on_failure_callback=send_task_failure_alert,
    )

    @task
    def create_main_table():
        create_table(db=raw_db, schema="api", table_name=responses_table, cols_dict=responses_cols)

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
        >> [get_data, create_main_table(), create_delta_table()]
        >> load_delta()
        >> merge_data()
        >> drop_delta()
        >> end_task()
    )


read_simplesat_responses()
