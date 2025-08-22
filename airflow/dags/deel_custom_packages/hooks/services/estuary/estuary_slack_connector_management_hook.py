import re
import logging

from deel_custom_packages.hooks.services.slack.slack_sdk_hook import (
    SlackSDKHook
)

from deel_custom_packages.hooks.estuary_flow_hook import (
    EstuaryFlowHook
)


class EstuarySlackConnectorManagementHook:
    """
    This class is responsible managing the Estuary Slack Connector
    configuration, adding and removing channels from the Estuary Slack Connector
    configuration according to the Estuary App Permissions.

    Args:
        slack_app_token (str): Slack App Token for authentication.
        slack_app_signing_secret (str): Slack App Signing Secret for verification.

    Returns:
        EstuarySlackConnectorManagementHook: An instance of the EstuarySlackConnectorManagementHook class.
    """

    def __init__(
        self,
        estuary_connector_name: str,
        slack_app_token: str,
        slack_app_signing_secret: str
    ):
        self.__logger = logging.getLogger(__name__)

        self.estuary_connector_name = estuary_connector_name
        self.slack_app_token = slack_app_token
        self.slack_app_signing_secret = slack_app_signing_secret

        self.estuary_flow_hook = EstuaryFlowHook()

        self.slack_sdk_hook = SlackSDKHook(
            token=slack_app_token,
            signing_secret=slack_app_signing_secret
        )

    def __get_slack_app_channels(self, channel_types: list[str] = ['public_channel']) -> list[str]:
        """
        This function is reponsible for getting the Slack
        channels to which the slack App has joined.

        Args:
            channel_types (list[str]): A list of channel types to filter the channels.
                Default is ['public_channel'] which retrieves public channels.

        Returns:
            list[str]: A list of Slack channel names to which the Slack App is a member.
        """
        self.__logger.info(
            f"Getting Slack Channels for the Given Slack APP. Channel Types: {channel_types}."
        )

        channels, _ = self.slack_sdk_hook.get_user_conversations(
            conversation_types=channel_types,
            exclude_archived=True,
            limit=100,
            get_all_results=True
        )

        if len(channels) == 0:
            self.__logger.warning(
                "There are no Slack Channels for the Given Slack APP. "
                f"Channel Types: {channel_types}. Returning an Empty Object."
            )
            return []

        channel_list: list[str] = list(map(lambda channel: channel.get('name_normalized'), channels))

        self.__logger.info(
            f"Retrieved {len(channel_list)} Slack Channels for the Given Slack APP. Channel Types: {channel_types}."
        )

        return channel_list

    def __get_estuary_slack_connector_specs(self) -> dict:
        """
        This function returns the Estuary Slack connector specifications

        Returns:
            dict: A dictionary containing the Slack connector specifications.
        """

        self.__logger.info(
            f"Getting Estuary connector configurations. Connector Name: {self.estuary_connector_name}"
        )

        connectors_config: dict = self.estuary_flow_hook.get_connector_configurations(
            estuary_connector_name=self.estuary_connector_name
        )

        connector_config: dict = connectors_config.get(f"{self.estuary_connector_name}/source-slack", None)

        if not connector_config:
            raise RuntimeError(f"Connector configurations not found. Connector name: {self.estuary_connector_name}.")

        connector_docker_image: str = connector_config.get("endpoint", {}).get("connector", {}).get("image", "")

        if not connector_docker_image.startswith("ghcr.io/estuary/source-slack"):
            raise RuntimeError(
                "The configuration doesn't belong to a Slack Connector."
                f" Found connector image: {connector_docker_image}."
                " Retreiving empty connector channel list."
            )

        return connector_config

    def update_channel_list(self, channel_filter: str = None) -> bool:
        """
        This function updates the Estuary connector channels list based on
        the channels on which your slack bot is as well as based on the
        filtering pattern provided in the function parameters.

        Args:
            channel_filter (str): A regex pattern to filter the channels that must be
            considered to be added to the connector channel list. If not provided
            will not apply any filter and will consider all channels on which
            the Slack App is in.

        Returns:
            bool: A boolean flag which is true when the operation is executed successfully.
        """

        estuary_connector_specs: dict = self.__get_estuary_slack_connector_specs()

        current_connector_channels: list[str] = (
            estuary_connector_specs
            .get("endpoint", {})
            .get("connector", {})
            .get("config", {})
            .get("channel_filter", [])
        )

        available_slack_channels: list[str] = self.__get_slack_app_channels()

        if channel_filter:
            self.__logger.info(
                f"Applying channel pattern filtering to available Slack Channels. Pattern: {channel_filter}."
            )

            available_slack_channels = list(
                filter(
                    lambda channel: re.search(channel_filter, channel),
                    available_slack_channels
                )
            )

        if set(current_connector_channels) == set(available_slack_channels):
            self.__logger.info(
                "The Estuary Slack Connector Channel List is already up to date. "
                f"Current Channels: {current_connector_channels}. "
                f"Available Channels: {available_slack_channels}. "
                f"Connector Name: {self.estuary_connector_name}. "
                "No changes will be made."
            )

            return True

        self.__logger.info(
            f"Defining the following channels to the Estuary connector config: {available_slack_channels}."
            f" Connector name: {self.estuary_connector_name}"
        )

        connector_config: dict = {
            "channel_filter": available_slack_channels,
            "credentials": {
                "api_token": self.slack_app_token,
                "option_title": "API Token Credentials"
            },
            "sops": None
        }

        estuary_connector_specs["endpoint"]["connector"]["config"].update(connector_config)

        # Remove Keys not needed for connector update operations
        del estuary_connector_specs["endpoint"]["connector"]["config"]["sops"]
        del estuary_connector_specs["expectPubId"]

        self.estuary_flow_hook.publish_estuary_connector(
            estuary_connector_name=f"{self.estuary_connector_name}/source-slack",
            connector_specs=estuary_connector_specs,
            is_capture=True
        )

        return True
