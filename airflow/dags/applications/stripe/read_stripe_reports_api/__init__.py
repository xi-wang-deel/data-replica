"""
This DAG ingests the stripe_fees.itemized.1 report from stripe. In this DAG
- We create, check for the report status, then download the report. (see StripeReportsOperator docs for details)
- Dedup the report by getting rows unique on balance_transaction_id, incurred_at, and amount.
- This DAG creates and loads the following tables. The table names align with the report name.
    - raw.api.stripe_fees_itemized_1
    - raw.api.balance_change_from_activity_itemized_1
"""
from applications.stripe.read_stripe_reports_api.utils import reports_config
from datetime import datetime, timedelta
from airflow.decorators import dag, task, task_group
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod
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
import logging
import os
import pendulum


log = logging.getLogger("airflow.task")

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
schema = "api"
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
    dag_id=get_current_folder_name(),  # read_stripe_reports_api
    schedule="@daily" if is_prod() else None,
    start_date=datetime(2024, 9, 2),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Load stripe Fee report data into snowflake",
    doc_md=__doc__,
    tags=["stripe", "api", "load"],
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
        report_name: str,
        main_cols: dict,
        delta_cols: dict,
        unique_keys: list,
        dedup_order_by: str,
        has_custom_cols: bool = False,
    ):
        table_name = report_name.replace(".", "_")

        @task
        def get_data(**kwargs):
            custom_cols = list(delta_cols.keys()) if has_custom_cols else []
            get_stripe_fees_data = StripeReportsOperator(
                task_id="get_data",
                report_name=report_name,
                start_date=kwargs["params"]["start_date"],
                end_date=kwargs["params"]["end_date"],
                columns=custom_cols,
            )
            return get_stripe_fees_data.execute(kwargs)

        @task
        def create_main_table(ti):
            create_table(
                db=raw_db,
                schema=schema,
                table_name=table_name,
                cols_dict=main_cols,
                role=role,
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
                cols_dict=delta_cols,
                drop_first=True,
                role=role,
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
        def dedup_delta():
            dedup_table(
                db=raw_db,
                schema=schema,
                table_name=f"{table_name}_delta",
                unique_keys=unique_keys,
                order_by=dedup_order_by,
                role=role,
                warehouse=warehouse,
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
            get_data()
            >> [create_main_table(), create_delta_table()]
            >> load_delta()
            >> dedup_delta()
            >> merge_data()
            >> drop_delta()
        )

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task successfully")

    task_groups = []
    for config in reports_config():
        table_name = config["report_name"].replace(".", "_")
        group = extract_load.override(group_id=f"load_{table_name}")(**config)
        task_groups.append(group)

    start_task() >> task_groups >> end_task()


main()
