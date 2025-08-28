from deel_custom_packages.utils.airflow_utils import is_prod

from deel_custom_packages.utils.aws_utils import Secrets

from deel_custom_packages.hooks.processing.ingestion.slack_ingestion_hook import (
    SlackIngestionHook
)

channel_groups = {
    "customer_success_channels": {
        "slack_credentials_secret": "SLACK_ESTUARY_EXTERNAL_APP_USER",
        "channel_filter": "cs-*"
    }
}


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
    slack_bot_credentials: dict = eval(Secrets.get_secret(slack_credentials_secret))

    if not slack_bot_credentials:
        raise ValueError(f"Slack bot credentials for '{slack_credentials_secret}' not found.")

    return SlackIngestionHook(
        slack_app_token=slack_bot_credentials.get("token"),
        slack_app_signing_secret=slack_bot_credentials.get("signing_secret", None),
        snowflake_environment="prod" if is_prod() else "dev",
        snowflake_role="LOADER" if is_prod() else "DEVELOPER",
        snowflake_warehouse="LOADING" if is_prod() else "DEV",
        snowflake_target_database="RAW" if is_prod() else "DEV_RAW",
        snowflake_target_schema="SLACK_DEEL_EXTERNAL_STREAM"
    )
