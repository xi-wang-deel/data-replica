import os
import logging

from datetime import datetime, timedelta

from airflow.decorators import dag
from airflow.utils.task_group import TaskGroup
from airflow.decorators import task

from deel_custom_packages.utils.aws_utils import Secrets

from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack

from deel_custom_packages.operators.looker import LookerIngestionOperator
from deel_custom_packages.hooks.looker_sdk_hook import LookerDatasets

import looker_api.looker_data_dictionary.utils.looker_dictionary_utils as looker_dictionary_extractor
import looker_api.looker_data_dictionary.utils.views_sql_table_utils as looker_views_extractor


logger = logging.getLogger("airflow.task")

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2024, 2, 28),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}

extraction_config = {
    "snowflake_database": os.environ.get("SNOWFLAKE_RAW_DB"),
    "snowflake_schema": "API",
    "snowflake_role": "LOADER" if is_prod() else "DEVELOPER",
    "snowflake_warehouse": "LOADING" if is_prod() else "DEV",
    "looker_base_url": Secrets.get_secret("LOOKER_BASE_URL"),
    "looker_credentials_client_id": Secrets.get_secret("AIRFLOW_LOOKER_CLIENT_ID"),
    "looker_credentials_client_secret": Secrets.get_secret("AIRFLOW_LOOKER_CLIENT_SECRET"),
}


@dag(
    schedule="45 2 * * *",
    dag_id=get_current_folder_name(),  # looker_data_dictionary
    max_active_runs=1,
    catchup=False,
    tags=["looker", "api", "data dictionary"],
    default_args=default_args,
    description="Gets All Looker Models and explores to build Looker's data dictionary.",
    dagrun_timeout=timedelta(minutes=120),
)
def looker_data_dictionary():

    @task
    def start():
        logger.info("Starting Looker data ingestion DAG.")

    @task
    def end():
        logger.info("Finishing Looker data ingestion DAG.")

    @task
    def extract_looker_dictionary_data():
        logger.info("Starting looker data dictionary tables data extraction.")
        looker_dictionary_extractor.execute()

    with TaskGroup(group_id="looker_boards_ingestion") as looker_boards_ingestion:
        ingest_looker_boards = LookerIngestionOperator(
            task_id="ingest_looker_boards",
            target_dataset=LookerDatasets.ALL_BOARDS,
            looker_requests_parameters={
                "timeout": 1200,
                "fields": (
                    "can,content_metadata_id,created_at,deleted_at,description,id,"
                    "section_order,title,updated_at,user_id,primary_homepage"
                ),
            },
            **extraction_config
        )

        ingest_looker_board_sections = LookerIngestionOperator(
            task_id="ingest_looker_board_sections",
            target_dataset=LookerDatasets.ALL_BOARD_SECTIONS,
            looker_requests_parameters={
                "timeout": 1200,
                "fields": (
                    "can,created_at,deleted_at,description,board_id,id,item_order,visible_item_order,title,updated_at"
                ),
            },
            **extraction_config
        )
        # Excluding the `location` field as it was causing the SDK to fail.
        fields = (
            "can,content_created_by,content_favorite_id,content_metadata_id,content_updated_at,custom_description,"
            "custom_title,custom_url,dashboard_id,description,favorite_count,board_section_id,id,image_url,look_id,"
            "lookml_dashboard_id,order,title,url,use_custom_description,use_custom_title,use_custom_url,view_count,"
            "custom_image_data_base64,custom_image_url,use_custom_image"
        )
        ingest_looker_board_items = LookerIngestionOperator(
            task_id="ingest_looker_board_items",
            target_dataset=LookerDatasets.ALL_BOARD_ITEMS,
            looker_requests_parameters={
                "timeout": 1200,
                "fields": fields,
            },
            **extraction_config
        )

        ingest_looker_content_validation = LookerIngestionOperator(
            task_id="ingest_looker_content_validation",
            target_dataset=LookerDatasets.CONTENT_VALIDATION,
            **extraction_config
        )

        [
            ingest_looker_boards,
            ingest_looker_board_sections,
            ingest_looker_board_items,
            ingest_looker_content_validation,
        ]

    with TaskGroup(
        group_id="looker_dashboards_ingestion"
    ) as looker_dashboards_ingestion:
        ingest_looker_dashboards = LookerIngestionOperator(
            task_id="ingest_looker_dashboards",
            target_dataset=LookerDatasets.ALL_DASHBOARDS,
            **extraction_config
        )

        ingest_looker_dashboards_elements = LookerIngestionOperator(
            task_id="ingest_looker_dashboards_elements",
            target_dataset=LookerDatasets.DASHBOARD_ELEMENTS,
            retries=0,
            looker_requests_parameters={
                "dashboards": """
                    {{
                        ti.xcom_pull(task_ids='looker_dashboards_ingestion.ingest_looker_dashboards',key='return_value')
                    }}
                """.strip(),
                "batch_size": 10,
                "timeout": 1200,
            },
            **extraction_config
        )

        ingest_looker_dashboards >> ingest_looker_dashboards_elements

    with TaskGroup(
        group_id="extract_view_sql_table_tasks"
    ) as extract_view_sql_table_tasks:

        @task
        def parse_views():
            file_paths = looker_views_extractor.get_looker_file_paths()
            return looker_views_extractor.parse_lokml_views(file_paths)

        @task
        def load_snowflake(data):
            looker_views_extractor.insert_snowflake(data)

        load_snowflake(parse_views())

    (
        start()
        >> [
            extract_looker_dictionary_data(),
            looker_dashboards_ingestion,
            looker_boards_ingestion,
            extract_view_sql_table_tasks,
        ]
        >> end()
    )


looker_data_dictionary()
