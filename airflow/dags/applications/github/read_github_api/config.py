from deel_custom_packages.utils.airflow_utils import is_prod

from deel_custom_packages.utils.aws_utils import Secrets

from deel_custom_packages.hooks.processing.ingestion.github_ingestion_hook import GitHubIngestionHook


def get_github_ingestion_hook(github_credentials_secret: str) -> GitHubIngestionHook:
    """
    This function retrieves an instance of the GitHubIngestionHook

    Args:
        github_credentials_secret (str): GitHub credentials AWS secret key.

    Returns:
        GitHubIngestionHook: An instance of GitHubIngestionHook
    """

    github_credentials: dict = eval(Secrets.get_secret(github_credentials_secret))

    if not github_credentials:
        raise ValueError(f"GitHub credentials for '{github_credentials_secret}' not found.")

    return GitHubIngestionHook(
        snowflake_environment="prod" if is_prod() else "dev",
        snowflake_role="LOADER" if is_prod() else "DEVELOPER",
        snowflake_warehouse="LOADING" if is_prod() else "DEV",
        snowflake_target_database="RAW" if is_prod() else "DEV_RAW",
        snowflake_target_schema="GITHUB_STREAM",
        organization="letsdeel",
        app_client_id=github_credentials.get("client_id"),
        app_private_key=github_credentials.get("private_key"),
        app_installation_id=github_credentials.get("installation_id")
    )
