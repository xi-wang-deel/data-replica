from datetime import datetime, timedelta
from airflow.decorators import dag, task, task_group
from applications.zendesk.read_zendesk_custom_objects_api.utils import table_configs
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.zendesk_utils import ZendeskApiOperator
from deel_custom_packages.utils.snowflake_utils import Snowflake
import logging
import os


log = logging.getLogger("airflow.task")

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
schema = "api"
table_configs = table_configs()
conn = Snowflake(snowflake_env="prod")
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
    description="Load Zendesk Custom Objects API",
    tags=["zendesk", "api"],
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
        update_ts_column: str = None,
    ):
        @task
        def get_data(table_name, **kwargs):
            get_data = ZendeskApiOperator(
                task_id="get_data",
                dataset=table_name,
                date=kwargs["params"]["updated_at"],
            )
            return get_data.execute(kwargs)

        @task
        def create_main_table(ti):
            conn.create_table(
                db=raw_db,
                schema=schema,
                table_name=table_name,
                cols_dict=main_table_cols,
                role=role,
                warehouse=warehouse,
            )

            conn.add_new_api_cols(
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
            conn.create_table(
                db=raw_db,
                schema=schema,
                table_name=f"{table_name}_delta",
                cols_dict=delta_table_cols,
                drop_first=True,
                role=role,
                warehouse=warehouse,
            )

            conn.add_new_api_cols(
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
            conn.load_delta_table(
                task_id=f"load_{table_name}.get_data",
                ti=ti,
                role=role,
                warehouse=warehouse,
                key="sql_copy",
            )

        @task
        def dedup_delta():
            conn.dedup_table(
                db=raw_db,
                schema=schema,
                table_name=f"{table_name}_delta",
                unique_keys=unique_keys,
                order_by=update_ts_column,
                role=role,
                warehouse=warehouse,
            )

        @task
        def merge_data():
            conn.insert_delta_data(
                db=raw_db,
                table_name=table_name,
                unique_key=unique_keys,
                role=role,
                warehouse=warehouse,
                strategy=delta_merge_strategy,
                update_ts_col=update_ts_column,
            )

        @task
        def drop_delta():
            conn.drop_table(
                db=raw_db,
                schema=schema,
                table_name=f"{table_name}_delta",
                role=role,
                warehouse=warehouse,
            )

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

    extract_load_tasks = []
    for table in table_configs:
        table_name = table["table_name"]
        extract_load_tasks.append(extract_load.override(group_id=f"load_{table_name}")(**table))

    (
        start_task()
        >> extract_load_tasks
        >> end_task()
    )


main()
