"""
This DAG ingests the stripe_fees.itemized.1 report from stripe. In this DAG
- We create, check for the report status, then download the report. (see StripeReportsOperator docs for details)
- Dedup the report by getting rows unique on balance_transaction_id, incurred_at, and amount.
"""
import logging
from datetime import datetime, timedelta
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.stripe import StripeReportsOperator
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data,
    add_new_api_cols,
    dedup_table,
)
import os
import pendulum


log = logging.getLogger("airflow.task")

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
schema = "api"
table_delta_cols = {
    "fee_category": "VARCHAR",
    "balance_transaction_created": "TIMESTAMP_NTZ",
    "balance_transaction_id": "VARCHAR",
    "balance_transaction_description": "VARCHAR",
    "incurred_by": "VARCHAR",
    "incurred_by_type": "VARCHAR",
    "amount": "NUMBER",
    "tax": "NUMBER",
    "currency": "VARCHAR",
    "incurred_at": "TIMESTAMP_NTZ",
    "product_feature_description": "VARCHAR"
}
airflow_audit_cols = {
    "_audit_created_date": "timestamp_tz",
    "_audit_created_by": "varchar",
}
table_cols = {**table_delta_cols, **airflow_audit_cols}
table_name = "stripe_fees_itemized_1"
unique_keys = ["balance_transaction_id", "incurred_by", "amount"]
default_args = {
    "owner": get_owner("payments"),
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
    "params": {
        # According to stripe via email, the data latency for this report is 8 days
        "start_date": pendulum.today(tz="UTC").subtract(days=8).strftime("%Y-%m-%d"),
        "end_date": pendulum.today(tz="UTC").subtract(days=7).strftime("%Y-%m-%d"),
    },
}


@dag(
    dag_id=get_current_folder_name(),  # read_stripe_fees_api
    schedule="@daily",
    start_date=datetime(2024, 9, 2),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Load stripe Fee report data into snowflake",
    doc_md=__doc__,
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
        get_stripe_fees_data = StripeReportsOperator(
            task_id="get_data",
            report_name="stripe_fees.itemized.1",
            start_date=kwargs["params"]["start_date"],
            end_date=kwargs["params"]["end_date"],
            on_failure_callback=slack.send_task_failure_alert,
        )
        return get_stripe_fees_data.execute(kwargs)

    @task
    def create_main_table(ti):
        create_table(
            db=raw_db,
            schema=schema,
            table_name=table_name,
            cols_dict=table_cols,
        )
        add_new_api_cols(
            ti=ti,
            database=raw_db,
            schema=schema,
            table_name=table_name,
            csv_headers_task="get_data",
            csv_headers_xcom_key="csv_headers"
        )

    @task
    def create_delta_table(ti):
        create_table(
            db=raw_db,
            schema=schema,
            table_name=f"{table_name}_delta",
            cols_dict=table_delta_cols,
            drop_first=True,
        )
        add_new_api_cols(
            ti=ti,
            database=raw_db,
            schema=schema,
            table_name=f"{table_name}_delta",
            csv_headers_task="get_data",
            csv_headers_xcom_key="csv_headers"
        )

    @task
    def load_delta(ti):
        load_delta_table(task_id="get_data", ti=ti, key="sql_copy")

    @task
    def dedup_delta():
        dedup_table(
            db=raw_db,
            schema=schema,
            table_name=f"{table_name}_delta",
            unique_keys=unique_keys,
            order_by="incurred_at desc",
        )

    @task
    def merge_data():
        insert_delta_data(
            db=raw_db,
            table_name=table_name,
            unique_key=unique_keys,
        )

    @task
    def drop_delta():
        drop_table(db=raw_db, schema=schema, table_name=f"{table_name}_delta")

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
