from datetime import datetime, timedelta
from airflow.decorators import dag, task
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from deel_custom_packages.utils.slack_utils import slack_alert
from looker_api.looker_query_runner.utils.looker_history import (
    LookerRunInlineQuery,
    append_delta_rows,
    prepare_query,
)

default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2024, 2, 7),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}

SOURCE_TABLE = "RAW.API.LOOKER_HISTORY"
DESTINATION_TABLE = "RAW.DATA_OBSERVABILITY.LOOKER_HISTORY"


@dag(
    schedule="30 2 * * *",
    dag_id="looker_history",
    max_active_runs=1,
    catchup=False,
    tags=["looker", "history"],
    default_args=default_args,
)
def looker_history_dag():

    @task
    def get_data_and_load_to_s3(**context):

        if context["dag_run"].conf:
            query_filter = context["dag_run"].conf.get("query_filter")
        else:
            start_date = context["data_interval_start"].strftime("%Y-%m-%d %H:%M:%S")
            end_date = context["data_interval_end"].strftime("%Y-%m-%d %H:%M:%S")
            query_filter = f"{start_date} to {end_date}"

        print("QUERY FILTER:", query_filter)
        qry = prepare_query(query_filter)
        table_name = "looker_history"
        func_kwargs = {
            "result_format": "csv",
            "limit": -1,
            "body": qry,
        }
        func = "run_inline_query"
        looker_qry_runner = LookerRunInlineQuery(func, func_kwargs, table_name)
        return looker_qry_runner.load()

    load_delta = SnowflakeOperator(
        task_id="load_delta_table",
        execution_timeout=timedelta(minutes=60),
        snowflake_conn_id="snowflake_load_conn",
        sql="{{ task_instance.xcom_pull(task_ids='get_data_and_load_to_s3') }}",
    )

    @task
    def load_destination():
        append_delta_rows(
            SOURCE_TABLE, DESTINATION_TABLE, ["history_id", "query_id", "user_id"]
        )

    (get_data_and_load_to_s3() >> load_delta >> load_destination())


looker_history_dag()
