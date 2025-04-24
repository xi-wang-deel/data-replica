"""
This DAG loads data to
- raw.api.cal_routing_forms
- raw.api.cal_routing_form_responses
"""
from applications.read_cal_com.read_cal_com_routing_forms_api.utils import config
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
table_config = config()


@dag(
    dag_id=get_current_folder_name(),  # read_cal_com_routing_forms_api
    schedule="43 4 * * *" if is_prod() else None,
    start_date=datetime(2024, 9, 2),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Loads routing forms data from CalCom API to Snowflake",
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
        merge_strategy: str,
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
        def create_main_table():
            create_table(
                db=raw_db,
                schema=schema,
                table_name=table_name,
                cols_dict=main_table_cols,
                role=role,
                warehouse=warehouse,
            )

        @task
        def create_delta_table():
            create_table(
                db=raw_db,
                schema=schema,
                table_name=f"{table_name}_delta",
                cols_dict=delta_table_cols,
                drop_first=True,
                role=role,
                warehouse=warehouse,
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
                order_by=unique_keys,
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
                strategy=merge_strategy,
            )

        @task
        def drop_delta():
            drop_table(db=raw_db, schema=schema, table_name=f"{table_name}_delta", role=role, warehouse=warehouse)

        (
            get_data(table_name=table_name)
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

    routing_forms = []
    routing_form_responses = []
    for cnfg in table_config:
        table_name = cnfg["table_name"]
        if table_name == "cal_routing_forms":
            rf = extract_load.override(group_id=f"load_{table_name}")(**cnfg)
            routing_forms.append(rf)
        elif table_name == "cal_routing_form_responses":
            rfr = extract_load.override(group_id=f"load_{table_name}")(**cnfg)
            routing_form_responses.append(rfr)

    chain(
        start_task(),
        *routing_forms,
        *routing_form_responses,
        end_task()
    )


main()
