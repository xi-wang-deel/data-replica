import os
import logging
from datetime import datetime
from airflow.decorators import dag, task
from airflow.utils.task_group import TaskGroup
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from airflow.providers.amazon.aws.operators.s3 import (
    S3DeleteObjectsOperator,
    S3ListOperator,
)
from dag_owners.owners import get_owner
from datetime import timedelta
from deel_custom_packages.utils.slack_utils import dag_failure_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.airflow_utils import DatasetEnum
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.dbt_utils import (
    dbt_post_execution_callback,
)

CONFIG = {
    "admin_panel_sales_crediting_arr": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_arr",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
    "admin_panel_sales_crediting_bookings": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_bookings",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
    "admin_panel_sales_crediting_new_logos": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_new_logos",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
    "admin_panel_sales_crediting_bookings_live": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_bookings_live",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
    "admin_panel_sales_crediting_arr_live": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_arr_live",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
}

OUTBOUND_INTEGRATIONS = os.getenv("SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB", "OUTBOUND_INTEGRATIONS")
RAW = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
STAGE = f"{RAW}.API.S3_STAGE_LOOKER_EXPORTS"


sql = """
        COPY INTO @{stage}/{s3_path}/{table}
        from {db}.{schema}.{table}
        FILE_FORMAT = (
            FORMAT_NAME = '{file_format}'
            FIELD_OPTIONALLY_ENCLOSED_BY = '"'
            COMPRESSION = NONE
        )
        OVERWRITE = TRUE
        SINGLE = FALSE
        HEADER = TRUE
        max_file_size=10485760;
"""


log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}


@dag(
    dag_id=get_current_folder_name(),
    schedule=[DatasetEnum.CORE_DEEL_DATABASES.value],
    start_date=datetime(2025, 2, 27),
    on_failure_callback=dag_failure_callback,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Sends My Sales (for admin panel) to S3",
    tags=["send", "s3", "My Sales", "dataset"],
    render_template_as_native_obj=True,
    doc_md=(
        "This dag sends My Sales data to S3 to be used by the admin panel, "
        "for displaying comission data to sales reps. The DAG is triggered via dataset."
    ),
)
def main():

    @task
    def start_task():
        log.info("Starting the DAG")

    @task
    def end_task():
        log.info("Ending the DAG")

    dbt_build = DbtCoreOperator(
        task_id="dbt_build",
        dbt_command=f"dbt --use-experimental-parser build -s {' '.join(CONFIG.keys())}",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback,
    )
    tgs = []
    for table, config in CONFIG.items():
        group_id = f"{table}_s3_operations"
        with TaskGroup(group_id=group_id) as tg:
            files_to_delete = S3ListOperator(
                task_id="list_files_to_delete",
                bucket="{{ var.value.get('s3_bucket') }}",
                prefix=f"looker_exports/{config['s3_path']}/{table}*",
                aws_conn_id="s3_conn",
                apply_wildcard=True,
            )

            delete_files = S3DeleteObjectsOperator(
                task_id="delete_s3_objects",
                bucket="{{ var.value.get('s3_bucket') }}",
                keys=f"{{{{ ti.xcom_pull(task_ids='{group_id}.list_files_to_delete') }}}}",
                aws_conn_id="s3_conn",
            )

            unload_data = SnowflakeOperator(
                task_id="unload_data",
                sql=sql.format(
                    stage=STAGE,
                    s3_path=config["s3_path"],
                    db=OUTBOUND_INTEGRATIONS,
                    schema=config["schema"],
                    table=table,
                    file_format=config["file_format"],
                ),
                snowflake_conn_id="snowflake_load_conn",
                schema="API",
                database=RAW,
            )

            files_to_delete >> delete_files >> unload_data
        tgs.append(tg)

    start_task() >> dbt_build >> tgs >> end_task()


main()
