import os
import logging
from datetime import datetime
from airflow.decorators import dag, task
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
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
from airflow.models.param import Param

params = {
    "analysed_month": Param(
        default="",
        type="string",
        description=("The analysed_month to export (format: YYYY-MM-01 e.g.: 2025-06-01)."
                     "If not set, will use the data interval start."),
    ),
}

log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}


@dag(
    dag_id=get_current_folder_name(),
    schedule=[DatasetEnum.DBT_DS_MONTHLY__RUN_DBT_MODELS.value],
    start_date=datetime(2025, 7, 25),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Sends Credit Control data to S3",
    tags=["send", "s3", "credit_control"],
    render_template_as_native_obj=True,
    params=params,
)
def main():

    @task
    def setup_vars(**context):
        s3_path = "external_data/credit_control"
        csv_file_name = "credit_control_analytics_prediction.csv"
        schema = "dbt_credit_control"
        table_name = "credit_control_analytics_prediction_s3"
        file_format = "csv_format"
        raw_db = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
        outbound_integrations_db = os.getenv(
            "SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB", "DEV_OUTBOUND_INTEGRATIONS"
        )

        s3_bucket = Variable.get("s3_bucket")  # deel-data(-dev)
        analysed_month = context["params"].get("analysed_month")

        if not analysed_month:
            analysed_month = context.get("data_interval_start").strftime("%Y-%m-01")

        unload_sql = f"""
            USE SCHEMA {raw_db}.API;
            COPY INTO @S3_STAGE_LOOKER_EXPORTS/{s3_path}/{csv_file_name}
            from ( SELECT * FROM {outbound_integrations_db}.{schema}.{table_name}
                   WHERE analysed_month = '{analysed_month}' )
            FILE_FORMAT = (FORMAT_NAME = '{file_format}'
                            COMPRESSION=None
                            FIELD_DELIMITER=','
                            RECORD_DELIMITER='\\n'
                            FIELD_OPTIONALLY_ENCLOSED_BY='"'
                            NULL_IF=('NULL', 'null')
                            EMPTY_FIELD_AS_NULL=FALSE)
            OVERWRITE = TRUE
            SINGLE = TRUE
            HEADER = TRUE
            -- max_file_size=10485760;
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
    setup_vars() >> dbt_build >> unload_to_s3


main()
