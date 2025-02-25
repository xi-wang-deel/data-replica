import os
import logging
from datetime import datetime, timedelta
from airflow.decorators import dag, task
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from looker_api.looker_query_runner.utils.looker_history import (
    LookerRunInlineQuery,
    append_delta_rows,
    prepare_query,
    apply_schema_changes,
)

log = logging.getLogger("airflow.task")

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2024, 2, 7),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}
RAW_DB = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
SOURCE_TABLE = f"{RAW_DB}.API.LOOKER_HISTORY_DELTA"
DESTINATION_TABLE = f"{RAW_DB}.DATA_OBSERVABILITY.LOOKER_HISTORY"

"""
Loads looker history onto Snowflake.
In order to run the dag in backfill mode, execute the dag with the below config:
{
  "start_date": "YYYY-MM-DD",
  "end_date": "YYYY-MM-DD",
  "batch_size": "num_of_days"
}

"""


@dag(
    schedule="30 2 * * *",
    dag_id=get_current_folder_name(),  # looker_history
    max_active_runs=1,
    catchup=False,
    tags=["looker", "history"],
    default_args=default_args,
    params={
        "start_date": "YYYY-MM-DD",
        "end_date": "YYYY-MM-DD",
        "batch_size": "Num of days",
    },
)
def looker_history_dag():

    @task(multiple_outputs=True)
    def get_data_and_load_to_s3(**context):
        TIMEOUT = 900
        table_name = "looker_history"
        func_kwargs = {
            "result_format": "csv",
            "limit": -1,
            "transport_options": {"timeout": TIMEOUT},
        }
        func = "run_inline_query"

        if context["dag_run"].conf:
            try:
                start_date = context["dag_run"].conf.get("start_date")
                end_date = context["dag_run"].conf.get("end_date")
                batch_size = int(context["dag_run"].conf.get("batch_size", 7))
                qry = prepare_query("")
                func_kwargs["body"] = qry
                looker_qry_runner = LookerRunInlineQuery(func, func_kwargs, table_name)
                return looker_qry_runner.backfill(
                    start_date=start_date, end_date=end_date, batch_size=batch_size
                )
            except KeyError:
                raise KeyError(
                    """start_date or end_date keys not found. Make sure you passed a dict with the below format:
                {
                    'start_date': 'YYYY-MM-DD',
                    'end_date': 'YYYY-MM-DD',
                    'batch_size': 'num_of_days'
                }
            """
                )
        else:
            start_date = context["data_interval_start"].strftime("%Y-%m-%d %H:%M:%S")
            end_date = context["data_interval_end"].strftime("%Y-%m-%d %H:%M:%S")
            query_filter = f"{start_date} to {end_date}"
            log.info(f"QUERY FILTER: {query_filter}")
            qry = prepare_query(query_filter)
            func_kwargs["body"] = qry
            looker_qry_runner = LookerRunInlineQuery(func, func_kwargs, table_name)
            return looker_qry_runner.load()

    @task
    def check_table_schemas(headers):
        apply_schema_changes([SOURCE_TABLE, DESTINATION_TABLE], headers)

    get_data = get_data_and_load_to_s3()

    load_delta = SnowflakeOperator(
        task_id="load_delta_table",
        execution_timeout=timedelta(minutes=60),
        snowflake_conn_id="snowflake_load_conn",
        sql="{{ task_instance.xcom_pull(task_ids='get_data_and_load_to_s3', key='query') }}",
    )

    # get_data["query"],
    @task
    def load_destination():
        append_delta_rows(SOURCE_TABLE, DESTINATION_TABLE, ["history_id"])

    (
        get_data
        >> check_table_schemas(get_data["headers"])
        >> load_delta
        >> load_destination()
    )


looker_history_dag()
