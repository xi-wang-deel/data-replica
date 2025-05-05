"""
This DAG is responsible for moving the Estuary Flow data
that lands to Snowflake Landing layer to Raw, using views
for streaming workflows and peristing data to the Raw layer
for performance improvement and long term data consumption.
"""

import logging

from datetime import datetime

from airflow.utils.task_group import TaskGroup

from airflow.decorators import dag, task

from dag_owners.owners import get_owner

from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import dag_failure_callback

from data_ingestion.estuary_cdc_raw_ingestion.config.estuary_flow_config import get_ingestion_config

from deel_custom_packages.hooks.snowflake_estuary_persistence_hook import SnowflakeEstuaryPersistenceHook


@dag(
    dag_id=get_current_folder_name(),  # estuary_raw_ingestion
    max_active_runs=1,
    start_date=datetime(2025, 4, 10),
    schedule_interval="0 * * * *" if is_prod() else None,
    tags=["ingestion", "streaming"],
    catchup=False,
    default_args={
        "owner": get_owner("data_platform")
    },
    on_failure_callback=dag_failure_callback,
    doc_md=__doc__
)
def main():

    logger = logging.getLogger("airflow.task")

    @task
    def start():
        logger.info("Starting DAG Execution.")

    @task
    def end():
        logger.info("Finishing DAG Execution.")

    _start = start()
    _end = end()

    for ingestion_config in get_ingestion_config():

        with TaskGroup(group_id=f"{ingestion_config.get('source_db', '')}_ingestion") as ingestion_tasks:

            snowflake_streaming_hook = SnowflakeEstuaryPersistenceHook(
                snowflake_landing_database=ingestion_config.get("snowflake_landing_database"),
                snowflake_raw_database=ingestion_config.get("snowflake_raw_database"),
                snowflake_role=ingestion_config.get("snowflake_role"),
                snowflake_warehouse=ingestion_config.get("snowflake_warehouse"),
                estuary_collection_prefix=ingestion_config.get("estuary_collection_prefix"),
                estuary_materialization_prefix=ingestion_config.get("estuary_materialization_prefix"),
                max_parallelism=ingestion_config.get("max_query_parallelism")
            )

            ingestion_schema_pattern = ingestion_config.get('snowflake_schema_pattern')

            @task
            def create_snowflake_streams(snowflake_schema_pattern: str):
                snowflake_streaming_hook.create_snowflake_streams(
                    snowflake_schema_pattern=snowflake_schema_pattern
                )

            @task
            def create_snowflake_raw_objects(snowflake_schema_pattern: str):
                snowflake_streaming_hook.create_snowflake_raw_tables(
                    snowflake_schema_pattern=snowflake_schema_pattern
                )

            @task
            def add_new_columns_to_raw_objects(snowflake_schema_pattern):
                snowflake_streaming_hook.add_new_columns_to_raw(
                    snowflake_schema_pattern=snowflake_schema_pattern
                )

            @task
            def merge_snowflake_raw_data(snowflake_schema_pattern):
                snowflake_streaming_hook.merge_raw_data(
                    snowflake_schema_pattern=snowflake_schema_pattern
                )

            (
                [
                    create_snowflake_streams(ingestion_schema_pattern),
                    (
                        create_snowflake_raw_objects(ingestion_schema_pattern) >>
                        add_new_columns_to_raw_objects(ingestion_schema_pattern)
                    )
                ] >> merge_snowflake_raw_data(ingestion_schema_pattern)
            )

        _start >> ingestion_tasks >> _end


main()
