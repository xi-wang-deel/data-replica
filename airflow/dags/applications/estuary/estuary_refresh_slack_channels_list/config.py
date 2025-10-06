from deel_custom_packages.utils.aws_utils import Secrets

from deel_custom_packages.hooks.services.estuary.estuary_slack_connector_management_hook import (
    EstuarySlackConnectorManagementHook
)

slack_connectors = {
    "deel/prod/source/slack/data/deel_external": {
        "slack_credentials_secret_name": "SLACK_ESTUARY_EXTERNAL_APP_USER",
        "channel_filter": "cs-*"
    }
}


def build_estuary_slack_connector_manager(
    estuary_connector_name: str,
    slack_credentials_secret_name: str
) -> EstuarySlackConnectorManagementHook:
    """
    This method builds a SlackSDKHook instance using the provided
    slack app credentials from AWS Secrets Manager.

    Args:
        estuary_connector_name (str): The name of the Estuary connector to be managed.
        slack_credentials_secret_name (str): The key for the Slack bot credentials in AWS Secrets Manager.

    Returns:
        SlackSDKHook: An instance of the SlackSDKHook class initialized with the App token and signing secret.
    """

    slack_bot_credentials: dict = eval(Secrets.get_secret(slack_credentials_secret_name))

    if not slack_bot_credentials:
        raise ValueError(f"Slack bot credentials for '{slack_credentials_secret_name}' not found.")

    return EstuarySlackConnectorManagementHook(
        estuary_connector_name=estuary_connector_name,
        slack_app_token=slack_bot_credentials.get("token"),
        slack_app_signing_secret=slack_bot_credentials.get("signing_secret", None)
    )
