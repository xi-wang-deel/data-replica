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

from data_ingestion.estuary_cdc_raw_ingestion.config.estuary_flow_config import (
    get_ingestion_config,
    get_snowflake_persistence_hook
)

dag_base_name: str = get_current_folder_name()  # estuary_raw_ingestion
environment_schedules = {"demo": "0 0 * * *", "dev": "0 0 * * *", "prod": "*/30 * * * *"}

for environment, schedule in environment_schedules.items():

    @dag(
        dag_id=f"{environment}_{dag_base_name}",
        max_active_runs=1,
        start_date=datetime(2025, 4, 10),
        schedule_interval=schedule if is_prod() else None,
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

        @task
        def create_snowflake_streams(snowflake_schema_pattern: str, snowflake_streaming_hook):
            snowflake_streaming_hook.create_snowflake_streams(
                snowflake_schema_pattern=snowflake_schema_pattern
            )

        @task
        def create_snowflake_raw_objects(snowflake_schema_pattern: str, snowflake_streaming_hook):
            snowflake_streaming_hook.create_snowflake_raw_tables(
                snowflake_schema_pattern=snowflake_schema_pattern
            )

        @task
        def add_new_columns_to_raw_objects(snowflake_schema_pattern, snowflake_streaming_hook):
            snowflake_streaming_hook.add_new_columns_to_raw(
                snowflake_schema_pattern=snowflake_schema_pattern
            )

        @task
        def merge_snowflake_raw_data(snowflake_schema_pattern, snowflake_streaming_hook):
            snowflake_streaming_hook.merge_raw_data(
                snowflake_schema_pattern=snowflake_schema_pattern
            )

        _start = start()
        _end = end()

        for ingestion_config in get_ingestion_config(environment=environment):

            with TaskGroup(group_id=f"{ingestion_config.get('source_db', '')}_ingestion") as ingestion_tasks:

                snowflake_streaming_hook_instance = get_snowflake_persistence_hook(ingestion_config=ingestion_config)
                ingestion_schema_pattern = ingestion_config.get('snowflake_schema_pattern')

                _create_snowflake_streams = (
                    create_snowflake_streams(ingestion_schema_pattern, snowflake_streaming_hook_instance)
                )
                _create_snowflake_raw_objects = (
                    create_snowflake_raw_objects(ingestion_schema_pattern, snowflake_streaming_hook_instance)
                )
                _add_new_columns_to_raw_objects = (
                    add_new_columns_to_raw_objects(ingestion_schema_pattern, snowflake_streaming_hook_instance)
                )
                _merge_snowflake_raw_data = (
                    merge_snowflake_raw_data(ingestion_schema_pattern, snowflake_streaming_hook_instance)
                )

                _create_snowflake_streams >> _create_snowflake_raw_objects >> _add_new_columns_to_raw_objects >> _merge_snowflake_raw_data  # noqa: E501

            _start >> ingestion_tasks >> _end

    main()
