"""
This DAG orchestrates the external S3 dara import workflow
loading data from deel-data-import bucket into Snowflake
tables.
"""

import logging

from datetime import datetime

from airflow.decorators import dag, task, task_group

from dag_owners.owners import get_owner

from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import dag_failure_callback

from data_ingestion.import_s3_data.config import (
    get_s3_data_import_client,
    get_source_configs
)

from deel_custom_packages.hooks.processing.ingestion.s3_data_import_hook import (
    S3DataImportHook
)


@dag(
    dag_id=get_current_folder_name(),  # import_s3_data
    max_active_runs=1,
    start_date=datetime(2025, 9, 30),
    schedule_interval="0 1 * * *",
    tags=["ingestion", "import", "s3"],
    catchup=False,
    default_args={
        "owner": get_owner("data_platform")
    },
    on_failure_callback=dag_failure_callback,
    doc_md=__doc__
)
def main():

    @task
    def start():
        logging.info("Starting Snowflake S3 Data Import DAG.")

    @task
    def end():
        logging.info("Finishing Snowflake S3 Data Import DAG.")

    @task_group
    def load_data(configs: list[dict]):

        @task(
            task_id="import_data",
            map_index_template="{{ task.op_kwargs['config']['snowflake_table'] }}"
        )
        def import_data(config: dict):
            logging.info(f"Starting S3 Data Import to Snowflake for {config['snowflake_table']}")

            snowflake_importer: S3DataImportHook = get_s3_data_import_client(
                snowflake_schema=config.get("snowflake_schema")
            )

            snowflake_importer.load(
                snowflake_table=config.get("snowflake_table"),
                snowflake_stage=config.get("snowflake_stage"),
                snowflake_stage_file_path=config.get("snowflake_stage_file_path"),
                file_format=config.get("file_format"),
                overwrite=config.get("overwrite")
            )

        import_data.expand(config=configs)

    _start = start()
    _end = end()

    for source, config in get_source_configs().items():
        _load_data = (
            load_data.override(group_id=f"import_{source}_data")(configs=config)
        )

        _start >> _load_data >> _end


main()
