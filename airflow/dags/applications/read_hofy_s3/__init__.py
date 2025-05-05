import os
import logging

from datetime import datetime
from airflow.decorators import dag, task
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.dbt_utils import dbt_post_execution_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.operators.dbt import DbtCoreOperator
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
        "load_historical": False,  # set to True when triggering manually for historical snapshots
    },
)
def main():
    """Main DAG: read Hofy S3 data and load into Snowflake, then run dbt."""

    # @task
    # def get_config(params):
    #     """Get the config based on the params"""
    #     if params["load_historical"]:
    #         return HISTORICAL_CONFIG
    #     return CONFIG

    @task
    def get_config(params) -> list[dict]:
        """For testing: return only the first config entry."""
        cfg = HISTORICAL_CONFIG if params["load_historical"] else CONFIG
        return [cfg[0]] if cfg else []

    @task
    def discover_patterns(config: list[dict]) -> dict[str, str]:
        """Generate filename regex patterns per table from the config."""
        shard_patterns: dict[str, str] = {}
        for entry in config:
            base = entry["s3_key"].split("/")[-1].rsplit(".", 2)[0]
            shard_patterns[entry["table_name"]] = fr"^{base}_[0-9]{{12}}\.json\.gz$"
        return shard_patterns

    @task
    def load_data(table: dict, patterns: dict[str, str]) -> None:
        """
        Loads data from S3 into Snowflake.

        This function creates a temporary stage in Snowflake, creates a table using a template,
        and then copies data from the stage into the table.

        - Creates a temporary stage.
        - Infers schema and creates table.
        - Copies files matching the pattern into the table.
        """
        table_name = table["table_name"]
        log.info(f"LOADING TABLE {table_name}")
        db: str = os.getenv("SNOWFLAKE_RAW_DB")
        file_format = f"{db}.api.JSON_FORMAT_STRIP_ARRAY"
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

        stage_name = f"{db}.api.s3_import_hofy_tmp"
        pattern = patterns[table_name]

        create_stage: str = f"""
          CREATE OR REPLACE STAGE {stage_name}
            URL='s3://{bucket_name}/hofy/load-testing/bigquery-results/'
            STORAGE_INTEGRATION = {storage_integration}
            FILE_FORMAT = {file_format};
        """
        # Create table using template
        create_table: str = f"""
          CREATE OR REPLACE TABLE {table_name}
          USING TEMPLATE (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(*))
            FROM TABLE(
              INFER_SCHEMA(
                LOCATION   => '@{stage_name}',
                FILE_FORMAT=> '{file_format}'
              )
            )
          );
        """
        copy_into: str = f"""
            COPY INTO {table_name}
            FROM @{stage_name}
            FILE_FORMAT = {file_format}
            PATTERN     = '{pattern}'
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

    config = get_config()
    patterns = discover_patterns(config=config)
    load_data.partial(patterns=patterns).expand(table=config) >> dbt_build


main()
