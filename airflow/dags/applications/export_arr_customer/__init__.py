import logging
from datetime import datetime

from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod
from airflow.decorators import dag, task
from airflow.utils.helpers import chain


doc_string = """
**export_arr_customer DAG**

This daily dag exports the data for arr customer from snowflake to s3 in following location

- deel-data/looker_exports/ARR_customer.csv
"""

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2021, 10, 4),
    "on_failure_callback": slack.send_dag_failure_alert,
}


@dag(
    dag_id=get_current_folder_name(),  # export_arr_customer
    schedule_interval="@daily" if is_prod() else None,
    start_date=datetime(2024, 7, 30),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    tags=["export", "s3", "arr_customer"],
    description="Export data in looker_exports folder in deel-data bucket",
    doc_md=doc_string,
    default_args=default_args,
)
def export_arr_customer():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        logging.info("starting task")

    load = SnowflakeOperator(
        task_id="export_arr_customer_file",
        snowflake_conn_id="snowflake_load_conn",
        sql="export.sql",
        database="RAW",
        schema="API",
        role="unloader",
    )

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        logging.info("ending task successfully")

    chain(start_task(), load, end_task())


export_arr_customer()
