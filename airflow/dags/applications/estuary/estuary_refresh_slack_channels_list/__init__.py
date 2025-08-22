"""
This DAG is responsible for updating the filters of the
Slack Deel External Connector, based on the channels to which
the Estuary External channels bot is a member of.
"""

import logging

from datetime import datetime

from airflow.decorators import dag, task

from deel_custom_packages.utils.os_utils import get_current_folder_name

from deel_custom_packages.hooks.services.estuary.estuary_slack_connector_management_hook import (
    EstuarySlackConnectorManagementHook
)

from applications.estuary.estuary_refresh_slack_channels_list.config import (
    slack_connectors,
    build_estuary_slack_connector_manager
)


@dag(
    dag_id=get_current_folder_name(),  # estuary_refresh_slack_channels_list
    schedule_interval="@hourly",
    start_date=datetime(2025, 8, 22),
    max_active_runs=1,
    catchup=False,
    tags=["estuary", "slack", "connector_management"],
    doc_md=__doc__
)
def main():

    @task
    def start():
        logging.info(
            "Starting External Ingestion Bot Auto Join DAG Execution."
        )

    @task
    def join_slack_channels(estuary_connector_name: str, chanel_filter: str, slack_credentials_secret_name: str):
        """
        This task triggers the workflow responsible for updating the Estuary connector Slack
        channels list based on the channels to which the Estuary External channels bot is a member of.

        Args:
            estuary_connector_name (str): The name of the Estuary connector to be managed.
            chanel_filter (str): The filter pattern to apply to the Slack channels.
            slack_credentials_secret_name (str): The key for the Slack bot credentials in AWS Secrets Manager

        Returns:
            Airflow Task: An Airflow task that updates the Estuary Slack Connector channel list.
        """

        estuary_hook: EstuarySlackConnectorManagementHook = (
            build_estuary_slack_connector_manager(
                estuary_connector_name=estuary_connector_name,
                slack_credentials_secret_name=slack_credentials_secret_name
            )
        )

        estuary_hook.update_channel_list(channel_filter=chanel_filter)

    @task
    def end():
        logging.info(
            "Finishing External Ingestion Bot Auto Join DAG Execution."
        )

    _start = start()
    _end = end()

    for connector_name, connector_config in slack_connectors.items():

        _join_slack_channels = join_slack_channels(
            estuary_connector_name=connector_name,
            chanel_filter=connector_config.get("channel_filter", ""),
            slack_credentials_secret_name=connector_config["slack_credentials_secret_name"]
        )

        _start >> _join_slack_channels >> _end


main()
