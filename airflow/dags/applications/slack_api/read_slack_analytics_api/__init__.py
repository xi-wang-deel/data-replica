import os
import logging
from datetime import datetime, timedelta
from airflow.decorators import dag, task, task_group
from airflow.models.param import Param
from airflow.providers.snowflake.transfers.copy_into_snowflake import (
    CopyFromExternalStageToSnowflakeOperator,
)
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from applications.slack_api.read_slack_analytics_api.slack_analytics_utils import (
    extract_and_stage,
    create_table,
    execute_query,
    backfill,
    check_configs,
    check_date_gaps,
    DB,
    SCHEMA_NAME,
    ROLE,
    WAREHOUSE,
    TABLE_CONFIGS,
    CREATE_STAGE,
    STAGE_NAME,
)

log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
    "params": {
        "table_name": Param(
            default=list(TABLE_CONFIGS.keys())[0], type="string", enum=list(TABLE_CONFIGS.keys())
        ),
        "start_date": Param(default="YYYY-MM-DD", type="string"),
        "end_date": Param(default="YYYY-MM-DD", type="string"),
    },
}


@dag(
    dag_id=get_current_folder_name(),
    schedule="40 5 * * *",
    start_date=datetime(2024, 9, 13),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    render_template_as_native_obj=True,
    description="Loads Slack API admin analytics data.",
    tags=["slack", "api"],
)
def main():

    @task
    def start():
        return True

    @task
    def end():
        return True

    @task
    def setup_schema_and_stage():
        execute_query(
            query=f"CREATE SCHEMA IF NOT EXISTS {DB}.{SCHEMA_NAME}",
            role=ROLE,
            warehouse=WAREHOUSE,
        )
        execute_query(query=CREATE_STAGE, role=ROLE, warehouse=WAREHOUSE)

    @task.branch(task_id="branch")
    def branch(**context):
        """Checks if run is a backfill."""
        return check_configs(**context)

    @task_group(group_id="backfill")
    def backfill_tg(params=None):

        @task
        def extract(**context):
            params = context["params"]
            start_date = params["start_date"]
            end_date = params["end_date"]
            table_name = params["table_name"]
            res = backfill(table_name, start_date, end_date)
            return res

        @task
        def setup_snowflake_table(**context):
            table_name = context["params"]["table_name"]
            column_dict = TABLE_CONFIGS[table_name]["columns"]
            # column_dict = TABLE_CONFIGS[type]["columns"]
            create_table(
                db=DB,
                schema=SCHEMA_NAME,
                table_name=table_name,
                cols_dict=column_dict,
                drop_first=False,
                role=ROLE,
                warehouse=WAREHOUSE,
            )

        @task(task_id="load_snowflake")
        def load(**context):
            files = context["ti"].xcom_pull(task_ids="backfill.extract")
            if not files:
                return "No files to load!"
            table_name = context["params"]["table_name"]
            load = CopyFromExternalStageToSnowflakeOperator(
                task_id=f"backfill_{table_name}",
                snowflake_conn_id="snowflake_load_conn",
                database=DB,
                schema=SCHEMA_NAME,
                table=table_name,
                stage=os.path.join(STAGE_NAME, table_name),
                files=files,
                file_format="(TYPE = 'JSON')",
                copy_options="""MATCH_BY_COLUMN_NAME='CASE_INSENSITIVE'
                                    INCLUDE_METADATA = (
                                        _ingested_at = METADATA$START_SCAN_TIME);""",
            )
            load.execute(context=context)

        setup_snowflake_table() >> extract() >> load()

    groups = []
    for table_name, config in TABLE_CONFIGS.items():
        cols_dict = config["columns"]
        group_id = f"extract_and_load_{table_name}"

        @task_group(group_id=group_id)
        def tg():

            @task(retries=2, retry_delay=timedelta(hours=3))
            def extract(
                table_name,
                **context,
            ):
                """
                Extracts data from Slack API and loads it to S3.
                If the file is not yet available it will retry.
                """
                files = []
                date = context["dag_run"].data_interval_start.strftime("%Y-%m-%d")
                if not TABLE_CONFIGS[table_name].get("metadata_only", False):
                    date_gaps = set(check_date_gaps(table_name=table_name))
                    if date in date_gaps:
                        date_gaps.remove(date)
                    if date_gaps:
                        log.info(
                            f"There are gaps in the data. Backfilling {len(date_gaps)} days."
                        )
                        files = backfill(
                            table_name=table_name, date_list=list(date_gaps)
                        )

                files.append(extract_and_stage(date=date, table_name=table_name))
                return [file for file in files if file]  # filter out empty files

            @task.short_circuit
            def check_response(group_id, **context):
                """If the response is empty, short circuit the task"""
                reponse = context["ti"].xcom_pull(task_ids=f"{group_id}.extract")
                log.info(f"Response: {reponse}")
                if reponse:
                    return True
                else:
                    return False

            @task
            def setup_snowflake_table(table_name, cols_dict):
                drop_first = TABLE_CONFIGS[table_name].get("drop_first", False)
                create_table(
                    db=DB,
                    schema=SCHEMA_NAME,
                    table_name=table_name,
                    cols_dict=cols_dict,
                    drop_first=drop_first,
                    role=ROLE,
                    warehouse=WAREHOUSE,
                )

            load = CopyFromExternalStageToSnowflakeOperator(
                task_id=f"load_{table_name}",
                snowflake_conn_id="snowflake_load_conn",
                database=DB,
                schema=SCHEMA_NAME,
                table=table_name,
                # columns_array=[col for col in cols_dict.keys() if col != "_ingested_at"],
                stage=os.path.join(STAGE_NAME, table_name),
                files=f"{{{{ ti.xcom_pull(task_ids='{group_id}.extract') }}}}",
                file_format="(TYPE = 'JSON')",
                copy_options="""MATCH_BY_COLUMN_NAME='CASE_INSENSITIVE'
                                INCLUDE_METADATA = (
                                    _ingested_at = METADATA$START_SCAN_TIME);""",
            )

            (
                setup_snowflake_table(table_name, cols_dict)
                >> extract(table_name)
                >> check_response(group_id)
                >> load
            )

        groups.append(tg())

    start() >> setup_schema_and_stage() >> branch() >> groups + [backfill_tg()] >> end()


main()
