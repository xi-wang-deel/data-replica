import os
import logging
from datetime import datetime
from deel_custom_packages.utils.slack_utils import slack
from airflow.decorators import dag, task
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.dbt_utils import dbt_post_execution_callback
from applications.read_hofy_s3.utils.utils import CONFIG, HISTORICAL_CONFIG

log = logging.getLogger("airflow.task")


@dag(
    dag_id=get_current_folder_name(),  # read_hofy_s3
    schedule="0 7 * * *",
    start_date=datetime(2024, 8, 15),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    tags=["hofy", "s3", "ingestion"],
    params={
        "load_historical": False  # set it to true when triggering the DAG manually to only historical snapshots.
    },
)
def main():

    # task to get the context and return the appropriate config
    @task
    def get_config(params):
        """Get the config based on the params"""
        if params["load_historical"]:
            return HISTORICAL_CONFIG
        else:
            return CONFIG

    @task
    def load_data(table: str) -> None:
        """
        Loads data from S3 into Snowflake.

        This function creates a temporary stage in Snowflake, creates a table using a template,
        and then copies data from the stage into the table.

        Parameters:
            None

        Returns:
            None
        """
        log.info(f"LOADING TABLE {table['table_name']}")
        db: str = os.getenv("SNOWFLAKE_RAW_DB")
        file_format = f"{db}.api.JSON_FORMAT_STRIP_ARRAY"
        stage_name = f"{db}.api.s3_import_hofy_tmp"

        # for csv files.
        if table["s3_key"].endswith(".csv"):
            file_format = f"{db}.api.csv_format_parse_header"
        log.info(f"file_format: {file_format}")

        # choose the correct storage integration and bucket based on the environment
        if not is_prod():
            storage_integration = "S3_DEEL_DATA_INTEG_DEV"
            bucket_name = "deel-data-import-dev"
            role = "DEVELOPER"
            warehouse = "DEV"
        else:
            storage_integration = "S3_DEEL_DATA_INTEG"
            bucket_name = "deel-data-import"
            role = "LOADER"
            warehouse = "LOADING"

        create_stage: str = f"""
            CREATE OR REPLACE temp STAGE {stage_name}
            URL='s3://{bucket_name}/hofy/'
            STORAGE_INTEGRATION = {storage_integration}
            file_format = {file_format};
        """

        # Create table using template
        create_table: str = f"""
            CREATE OR REPLACE TABLE {table['table_name']}
            USING TEMPLATE (
                SELECT ARRAY_AGG(object_construct(*))
                FROM TABLE(
                    INFER_SCHEMA(
                    LOCATION=>'@{stage_name}/{table['s3_key']}',
                    FILE_FORMAT=>'{file_format}'
                    )
                ));
        """

        # Copy data from stage into table
        copy_into = f"""
            copy into {table['table_name']}
            from @{stage_name}/{table['s3_key']}
            file_format= {file_format}
            MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE;
        """
        execute_query(
            [create_stage, create_table, copy_into],
            returns_results=False,
            role=role,
            warehouse=warehouse,
        )

    dbt_build = DbtCoreOperator(
        task_id="dbt_build",
        dbt_command="dbt --use-experimental-parser build -s tag:hofy",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback,
    )
    # load_data.expand(table=CONFIG) >> dbt_build
    config = get_config()
    load_data.expand(table=config) >> dbt_build


main()
