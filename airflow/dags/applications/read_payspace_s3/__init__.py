import logging
from datetime import datetime
from airflow.decorators import dag, task, task_group
from airflow.operators.empty import EmptyOperator
from airflow.providers.snowflake.transfers.copy_into_snowflake import (
    CopyFromExternalStageToSnowflakeOperator,
)
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from applications.read_payspace_s3.utils.payspace_utils import (
    setup_snowflake_objects,
    DB,
    SCHEMA,
    STAGE_NAME,
    FILE_FORMAT,
    TABLES_CONFIG,
)

log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
}


@dag(
    dag_id=get_current_folder_name(),  # read_payspace_s3
    schedule="0 22 4 * *",
    start_date=datetime(2024, 9, 2),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Load Payspace data from s3 to snowflake",
    tags=["S3", "ingestion", "payspace"],
)
def main():

    start = EmptyOperator(task_id="start")
    end = EmptyOperator(task_id="end")

    for table in TABLES_CONFIG:

        @task_group(group_id=f"load_{table['table_name']}")
        def payspace_group():
            table_name = table["table_name"]
            column_dict = table["columns"]

            @task
            def setup():
                setup_snowflake_objects(table_name=table_name, column_dict=column_dict)

            load_data = CopyFromExternalStageToSnowflakeOperator(
                task_id=f"load_{table_name}",
                snowflake_conn_id="snowflake_load_conn",
                database=DB,
                schema=SCHEMA,
                table=table_name,
                stage=STAGE_NAME,
                file_format=FILE_FORMAT,
                columns_array=[
                    col for col in column_dict.keys() if col != "_ingested_at"
                ],
                pattern=f".*{table_name}[.]csv",
            )

            setup() >> load_data

        start >> payspace_group() >> end


main()
