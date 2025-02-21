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
from airflow.models.variable import Variable
from dag_owners.owners import get_owner
from datetime import timedelta
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.airflow_utils import DatasetEnum
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.dbt_utils import (
    dbt_post_execution_callback,
)

log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}


@dag(
    dag_id=get_current_folder_name(),
    schedule=[DatasetEnum.CORE_DEEL_DATABASES.value],
    start_date=datetime(2025, 2, 8),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Sends Paroll Forecast to S3",
    tags=["send", "s3", "payroll", "forecast"],
    render_template_as_native_obj=True,
)
def main():

    @task
    def setup_vars():
        s3_path = f"external_data/payroll_forecast/{datetime.now().strftime('%Y%m%d')}"
        csv_file_name = "payroll_forecast.json"
        schema = "dbt_s3_unload"
        table_name = "rpt_payroll_forecast_full"
        file_format = "json_format"
        raw_db = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
        outbound_integrations_db = os.getenv(
            "SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB", "DEV_OUTBOUND_INTEGRATIONS"
        )
        s3_bucket = Variable.get("s3_bucket")  # deel-data(-dev)

        unload_sql = f"""
            USE SCHEMA {raw_db}.API;
            COPY INTO @S3_STAGE_LOOKER_EXPORTS/{s3_path}/{csv_file_name}
            from {outbound_integrations_db}.{schema}.{table_name}
            FILE_FORMAT = (FORMAT_NAME = '{file_format}'
                            COMPRESSION=None)
            OVERWRITE = TRUE
            HEADER = FALSE
            max_file_size=10485760;
            """
        return {
            "s3_path": s3_path,
            "csv_file_name": csv_file_name,
            "schema": schema,
            "table_name": table_name,
            "file_format": file_format,
            "raw_db": raw_db,
            "outbound_integrations_db": outbound_integrations_db,
            "s3_bucket": s3_bucket,
            "unload_sql": unload_sql,
        }

    dbt_build = DbtCoreOperator(
        task_id="dbt_build",
        dbt_command="dbt --use-experimental-parser build -s {{ ti.xcom_pull(task_ids='setup_vars')['table_name'] }}",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback,
    )

    unload_to_s3 = SnowflakeOperator(
        task_id="unload_to_s3",
        sql="{{ ti.xcom_pull(task_ids='setup_vars')['unload_sql'] }}",
        snowflake_conn_id="snowflake_load_conn",
        database="{{ ti.xcom_pull(task_ids='setup_vars')['raw_db'] }}",
        schema="API",
    )
    dbt_build >> unload_to_s3

    with TaskGroup(group_id="s3_cleanup") as tg:
        files_to_delete = S3ListOperator(
            task_id="list_files_to_delete",
            bucket="{{ ti.xcom_pull(task_ids='setup_vars')['s3_bucket'] }}",
            prefix=(
                "looker_exports/{{ ti.xcom_pull(task_ids='setup_vars')['s3_path'] }}/"
                "{{ ti.xcom_pull(task_ids='setup_vars')['table_name'] }}*"
            ),
            aws_conn_id="s3_conn",
            apply_wildcard=True,
        )

        delete_files = S3DeleteObjectsOperator(
            task_id="delete_s3_objects",
            bucket="{{ ti.xcom_pull(task_ids='setup_vars')['s3_bucket'] }}",
            keys="{{ ti.xcom_pull(task_ids='s3_cleanup.list_files_to_delete') }}",
            aws_conn_id="s3_conn",
        )
        files_to_delete >> delete_files
    setup_vars() >> dbt_build >> tg >> unload_to_s3


main()
