import logging

from datetime import datetime

from airflow.decorators import task, dag, task_group

from dag_owners.owners import get_owner

from applications.slack_api.read_slack_api.config import (
    build_slack_data_ingestion_hook,
    build_estuary_slack_management_hook,
    channel_groups
)

from deel_custom_packages.utils.os_utils import get_current_folder_name


@dag(
    dag_id=get_current_folder_name(),
    description="Ingest Slack Data from Slack API.",
    schedule="0 * * * *",
    start_date=datetime(2025, 8, 26),
    max_active_runs=1,
    catchup=False,
    tags=['slack', 'ingestion'],
    default_args={
        "owner": get_owner("data_platform")
    }
)
def main():

    @task
    def start():
        logging.info("Starting Slack Data Ingestion DAG.")

    @task
    def get_slack_channel_list(slack_credentials_secret: str, channel_filter: str):
        logging.info(f"Getting Source Slack Channel List for pattern: {channel_filter}.")

        slack_hook = build_slack_data_ingestion_hook(
            slack_credentials_secret=slack_credentials_secret
        )

        return slack_hook.get_slack_app_channels(
            channel_filter=channel_filter
        )

    @task
    def update_estuary_connector_config(
        slack_credentials_secret: str,
        estuary_connector_name: str,
        channel_list: list[str]
    ):
        logging.info("Updating Estuary Connector config with new Channels.")

        estuary_hook = build_estuary_slack_management_hook(
            slack_credentials_secret=slack_credentials_secret,
            estuary_connector_name=estuary_connector_name
        )

        estuary_hook.update_channel_list(
            channel_list=channel_list
        )

    @task
    def extract_slack_channel_messages(slack_credentials_secret: str, channel_list: list[dict]):
        logging.info(f"Starting the ingestion of Slack channel messages for {len(channel_list)} channels")

        slack_hook = build_slack_data_ingestion_hook(
            slack_credentials_secret=slack_credentials_secret
        )

        return slack_hook.extract_conversations_history(
            channel_list=channel_list
        )

    @task
    def load_slack_channel_messages(slack_credentials_secret: str, snowflake_copy_pattern: str):
        logging.info("Starting Slack Channel messages Snowflake data load.")

        slack_hook = build_slack_data_ingestion_hook(
            slack_credentials_secret=slack_credentials_secret
        )

        return slack_hook.load_conversations_history(
            staging_pattern_expression=snowflake_copy_pattern
        )

    @task
    def end():
        logging.info("Finishing Slack Data Ingestion DAG.")

    _start = start()
    _end = end()

    for channel_group, config in channel_groups.items():

        @task_group(group_id=f"ingest_{channel_group}_data")
        def ingestion_tasks():
            _get_slack_channel_list = get_slack_channel_list(
                slack_credentials_secret=config.get('slack_credentials_secret', ''),
                channel_filter=config.get('channel_filter', '')
            )

            _update_estuary_connector_config = update_estuary_connector_config(
                slack_credentials_secret=config.get('slack_credentials_secret', ''),
                estuary_connector_name=config.get('slack_estuary_connector', ''),
                channel_list=_get_slack_channel_list
            )

            _extract_slack_channel_messages = extract_slack_channel_messages(
                slack_credentials_secret=config.get('slack_credentials_secret', ''),
                channel_list=_get_slack_channel_list
            )

            _load_slack_channel_messages = load_slack_channel_messages(
                slack_credentials_secret=config.get('slack_credentials_secret', ''),
                snowflake_copy_pattern=_extract_slack_channel_messages
            )

            _start >> _get_slack_channel_list
            [_extract_slack_channel_messages, _update_estuary_connector_config] >> _load_slack_channel_messages
            _load_slack_channel_messages >> _end

        _start >> ingestion_tasks() >> _end


main()
