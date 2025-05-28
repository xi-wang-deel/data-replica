from datetime import datetime, timedelta
from airflow.decorators import dag, task, task_group
from applications.typeform.read_typeform_api.utils import configs
from dag_owners.owners import get_owner
from deel_custom_packages.operators.typeform import TypeformOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data,
)
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, dbt_post_execution_callback
import logging
import os


log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2022, 8, 7),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "doc_md": "README.md",
    "params": {
        "date_from": None,
        "date_to": None,
        "endpoints": [
            "mgUwvsKu",
            "dMKUxHlw",
            "fiTacGjM",
            "uCQtcNoh",
            "No8lb4eB",
            "qxOCY3x6",
            "dkXv5BrB",
            "mChFUBrz",
            "LVT4GbZt",
            "Stclo3y1",
            "pagiY5uG",
            "Ku4xnuGR",
            "yEIJRhBi",
            "ipMf6jUj",
            "CMGWAgg1",
        ],
    },
}

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
schema = "api"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"


@dag(
    dag_id=get_current_folder_name(),  # read_typeform_api
    schedule_interval="0 */3 * * *" if is_prod() else None,
    tags=["typeform", "api", "dbt"],
    default_args=default_args,
    render_template_as_native_obj=True,
    max_active_runs=1,
    doc_md="README.md",
    catchup=False,
)
def main():

    dbt_build = DbtCoreOperator(
        task_id="dbt_build",
        dbt_command=f"dbt --use-experimental-parser build -s tag:typeform {DBT_CONFIG}",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback
    )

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
            current_ds = kwargs["ds"]
            previous_ds = (datetime.strptime(current_ds, "%Y-%m-%d").date() - timedelta(days=1)).strftime("%Y-%m-%d")
            op = TypeformOperator(
                task_id="get_data",
                dataset=table_name,
                start_date=kwargs["params"]["date_from"] or previous_ds,
                end_date=kwargs["params"]["date_to"] or current_ds,
                endpoints=kwargs["params"]["endpoints"],
            )

            return op.execute(kwargs)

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
                task_id=f"load_{table_name}.get_data", ti=ti, key="sql_copy", role=role, warehouse=warehouse)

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
            get_data(table_name)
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
        log.info("ending task")

    task_groups = []
    for config in configs():
        table_name = config["table_name"]
        group = extract_load.override(group_id=f"load_{table_name}")(**config)
        task_groups.append(group)

    start_task() >> task_groups >> dbt_build >> end_task()


main()
