"""
This DAG loads data to
- raw.api.figma_component_actions_by_team
- raw.api.figma_component_actions_by_component
- raw.api.figma_component_usage_by_team
- raw.api.figma_component_usage_by_file
Please note that the API key expires every 3 months and we'll need to update it in the secrets manager.
Please see airflow/dags/deel_custom_packages/hooks/figma.py to update the API key.
"""
from applications.read_figma_api.utils import config
from datetime import datetime, timedelta
from airflow.decorators import dag, task, task_group
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.figma import FigmaOperator
from deel_custom_packages.utils.snowflake_utils import sf_prod_conn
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
    }
}
table_config = config()
library_file_key = "DtsfadHWxtkdJIiGkih7U0"


@dag(
    dag_id=get_current_folder_name(),  # read_figma_api
    schedule="23 5 * * *",
    start_date=datetime(2025, 7, 28),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Loads data from Figma API to Snowflake",
    doc_md=__doc__,
    tags=["ingestion", "api", "figma"],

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
        delta_table_cols: dict,
        main_table_cols: dict,
        delta_merge_strategy: str,
    ):
        @task
        def get_data(table_name, **kwargs):
            get_data = FigmaOperator(
                task_id="get_data",
                dataset=table_name,
                start_date=kwargs["params"]["start_date"] or kwargs["data_interval_start"].strftime("%Y-%m-%d"),
                end_date=kwargs["params"]["end_date"] or kwargs["data_interval_end"].strftime("%Y-%m-%d"),
                library_file_key=library_file_key,
            )
            return get_data.execute(kwargs)

        @task
        def create_main_table(ti):
            sf_prod_conn.create_table(
                db=raw_db,
                schema=schema,
                table_name=table_name,
                cols_dict=main_table_cols,
                role=role,
                warehouse=warehouse,
            )

            sf_prod_conn.add_new_api_cols(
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
            sf_prod_conn.create_table(
                db=raw_db,
                schema=schema,
                table_name=f"{table_name}_delta",
                cols_dict=delta_table_cols,
                drop_first=True,
                role=role,
                warehouse=warehouse,
            )

            sf_prod_conn.add_new_api_cols(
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
            sf_prod_conn.load_delta_table(
                task_id=f"load_{table_name}.get_data", ti=ti, key="sql_copy", role=role, warehouse=warehouse
            )

        @task
        def merge_data():
            sf_prod_conn.insert_delta_data(
                db=raw_db,
                table_name=table_name,
                unique_key=unique_keys,
                role=role,
                warehouse=warehouse,
                strategy=delta_merge_strategy,
            )

        @task
        def drop_delta():
            sf_prod_conn.drop_table(
                db=raw_db, schema=schema,
                table_name=f"{table_name}_delta",
                role=role,
                warehouse=warehouse,
            )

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

    extract_load_tasks = []
    for table in table_config:
        table_name = table["table_name"]
        extract_load_tasks.append(extract_load.override(group_id=f"load_{table_name}")(**table))

    (
        start_task()
        >> extract_load_tasks
        >> end_task()
    )


main()
