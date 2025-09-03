from deel_custom_packages.utils.airflow_utils import is_prod

from deel_custom_packages.utils.aws_utils import Secrets

from deel_custom_packages.hooks.processing.ingestion.slack_ingestion_hook import (
    SlackIngestionHook
)

from deel_custom_packages.hooks.services.estuary.estuary_slack_connector_management_hook import (
    EstuarySlackConnectorManagementHook
)

channel_groups = {
    "customer_success_channels": {
        "slack_credentials_secret": "SLACK_ESTUARY_EXTERNAL_APP_USER",
        "slack_estuary_connector": "deel/prod/source/slack/data/deel_external",
        "channel_filter": "^cs-.*$"
    }
}


def get_slack_bot_credentials(slack_credentials_secret: str) -> dict:
    """
    This function retrieves the Slack bot secrets to be used on
    Slack data ingestion operations.

    Args:
        slack_credentials_secret (str): The key for the Slack bot credentials in AWS Secrets Manager.

    Returns:
        dict: A dictionary containing the Slack Bot secrets pulled from AWS Secrets Manager.
    """

    slack_bot_credentials: dict = eval(Secrets.get_secret(slack_credentials_secret))

    if not slack_bot_credentials:
        raise ValueError(f"Slack bot credentials for '{slack_credentials_secret}' not found.")

    return slack_bot_credentials


def build_slack_data_ingestion_hook(slack_credentials_secret: str) -> SlackIngestionHook:
    """
    This method builds a SlackIngestionHook instance using the provided
    slack app credentials from AWS Secrets Manager.

    Args:
        slack_credentials_secret (str): The key for the Slack bot credentials in AWS Secrets Manager.

    Returns:
        SlackIngestionHook: An instance of the SlackIngestionHook class initialized with the App token and
            signing secret.
    """

    slack_bot_credentials: dict = get_slack_bot_credentials(
        slack_credentials_secret=slack_credentials_secret
    )

    return SlackIngestionHook(
        slack_app_token=slack_bot_credentials.get("token"),
        slack_app_signing_secret=slack_bot_credentials.get("signing_secret", None),
        snowflake_environment="prod" if is_prod() else "dev",
        snowflake_role="LOADER" if is_prod() else "DEVELOPER",
        snowflake_warehouse="LOADING" if is_prod() else "DEV",
        snowflake_target_database="RAW" if is_prod() else "DEV_RAW",
        snowflake_target_schema="SLACK_DEEL_EXTERNAL_STREAM"
    )


def build_estuary_slack_management_hook(
    slack_credentials_secret: str,
    estuary_connector_name: str
) -> EstuarySlackConnectorManagementHook:
    """
    This method builds a EstuarySlackConnectorManagementHook instance using the provided
    slack app credentials from AWS Secrets Manager.

    Args:
        slack_credentials_secret (str): The key for the Slack bot credentials in AWS Secrets Manager.
        estuary_connector_name (str): Target Estuary connector name.

    Returns:
        EstuarySlackConnectorManagementHook: An instance of the EstuarySlackConnectorManagementHook
            class initialized with the App token and signing secret.
    """

    slack_bot_credentials: dict = get_slack_bot_credentials(
        slack_credentials_secret=slack_credentials_secret
    )

    return EstuarySlackConnectorManagementHook(
        estuary_connector_name=estuary_connector_name,
        slack_app_token=slack_bot_credentials.get("token"),
        slack_app_signing_secret=slack_bot_credentials.get("signing_secret", None)
    )
