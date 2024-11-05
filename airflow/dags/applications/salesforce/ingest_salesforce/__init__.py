from datetime import datetime, timedelta
import logging

from dag_owners.owners import get_owner
from airflow.decorators import dag, task
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack

from deel_custom_packages.operators.SnowflakeToSalesforceOperator import (
    SnowflakeToSalesforceOperator,
)
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from applications.salesforce.ingest_salesforce.salesforce_config import MODELS_CONFIG

from deel_custom_packages.utils.airflow_utils import is_prod

log = logging.getLogger("airflow.task")

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 10, 25),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "params": {
        "stage": "raw.api.s3_salesforce_stage",
        "file_format": "s3_salesforce_format",
        "s3_int": "S3_DEEL_DATA_INTEG",
        "url": "s3://deel-data/staging/salesforce/",
        "model_config": MODELS_CONFIG,
    },
    "user_defined_macros": {
        "is_prod": is_prod,
    },
    "retry_delay": timedelta(minutes=1),
    "concurrency": 1,
}


@dag(
    dag_id=get_current_folder_name(),  # ingest_salesforce
    schedule_interval="@daily" if is_prod() else None,
    description="Send data fro mSF to SDFC",
    catchup=False,
    max_active_runs=1,
    concurrency=1,
    tags=["salesforce", "snowflake", "daily"],
    default_args=default_args,
    render_template_as_native_obj=True,
    doc_md="README.md",
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting DAG run...")

    create_schema = SnowflakeOperator(
        task_id="create_schema",
        sql="ddl/create_schema.sql",
        snowflake_conn_id="snowflake_load_conn",
    )

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("DAG run successfully.")

    for model, config in MODELS_CONFIG.items():
        load_salesforce = SnowflakeToSalesforceOperator(
            task_id=f"load_salesforce_{model}",
            model_config=config,
            model_name=model,
            operation="upsert",
            salesforce_object=config["salesforce_object"],
        )

        (start_task() >> create_schema >> load_salesforce >> end_task())


main()
