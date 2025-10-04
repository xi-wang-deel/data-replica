import logging

from datetime import datetime

from airflow.decorators import task, dag

from dag_owners.owners import get_owner

from deel_custom_packages.utils.os_utils import get_current_folder_name

from applications.github.read_github_api.config import get_github_ingestion_hook

from deel_custom_packages.hooks.processing.ingestion.github_ingestion_hook import GitHubIngestionHook


@dag(
    dag_id=get_current_folder_name(),
    description="Ingest GitHub Data from GitHub API.",
    schedule="0 * * * *",
    start_date=datetime(2025, 8, 26),
    max_active_runs=1,
    catchup=False,
    tags=['github', 'ingestion'],
    default_args={
        "owner": get_owner("data_platform")
    }
)
def main():

    @task
    def start():
        logging.info("Starting GitHub Data Ingestion")

    @task
    def extract_github_repositories():
        github_hook: GitHubIngestionHook = get_github_ingestion_hook(
            github_credentials_secret="GITHUB_INGESTION_APP_CREDENTIALS"
        )

        return github_hook.extract_github_repositories()

    @task
    def extract_github_branches():
        github_hook: GitHubIngestionHook = get_github_ingestion_hook(
            github_credentials_secret="GITHUB_INGESTION_APP_CREDENTIALS"
        )

        return github_hook.extract_github_branches()

    @task
    def extract_github_commits():
        github_hook: GitHubIngestionHook = get_github_ingestion_hook(
            github_credentials_secret="GITHUB_INGESTION_APP_CREDENTIALS"
        )

        return github_hook.extract_github_commits()

    @task
    def extract_github_pull_requests():
        github_hook: GitHubIngestionHook = get_github_ingestion_hook(
            github_credentials_secret="GITHUB_INGESTION_APP_CREDENTIALS"
        )

        return github_hook.extract_github_pull_requests()

    @task
    def load_github_repositories(snowflake_copy_pattern: str):
        github_hook: GitHubIngestionHook = get_github_ingestion_hook(
            github_credentials_secret="GITHUB_INGESTION_APP_CREDENTIALS"
        )

        return github_hook.load_snowflake_data(
            snowflake_target_table="repositories",
            snowflake_copy_pattern=snowflake_copy_pattern,
            primary_keys=["ID"],
            order_keys=["UPDATEDAT"]
        )

    @task
    def load_github_branches(snowflake_copy_pattern: str):
        github_hook: GitHubIngestionHook = get_github_ingestion_hook(
            github_credentials_secret="GITHUB_INGESTION_APP_CREDENTIALS"
        )

        return github_hook.load_snowflake_data(
            snowflake_target_table="branches",
            snowflake_copy_pattern=snowflake_copy_pattern,
            primary_keys=["ID"],
            order_keys=["target:committedDate::timestamp"]
        )

    @task
    def load_github_commits(snowflake_copy_pattern: str):
        github_hook: GitHubIngestionHook = get_github_ingestion_hook(
            github_credentials_secret="GITHUB_INGESTION_APP_CREDENTIALS"
        )

        return github_hook.load_snowflake_data(
            snowflake_target_table="commits",
            snowflake_copy_pattern=snowflake_copy_pattern,
            primary_keys=["ID", "REF"],
            order_keys=["committedDate"]
        )

    @task
    def load_github_pull_requests(snowflake_copy_pattern: str):
        github_hook: GitHubIngestionHook = get_github_ingestion_hook(
            github_credentials_secret="GITHUB_INGESTION_APP_CREDENTIALS"
        )

        return github_hook.load_snowflake_data(
            snowflake_target_table="pull_requests",
            snowflake_copy_pattern=snowflake_copy_pattern,
            primary_keys=["ID"],
            order_keys=["updatedAt"]
        )

    @task
    def end():
        logging.info("Finishing GitHub Data Ingestion")

    _extract_github_repositories = extract_github_repositories()
    _extract_github_branches = extract_github_branches()
    _extract_github_commits = extract_github_commits()
    _extract_github_pull_requests = extract_github_pull_requests()

    _load_github_repositories = load_github_repositories(_extract_github_repositories)
    _load_github_branches = load_github_branches(_extract_github_branches)
    _load_github_commits = load_github_commits(_extract_github_commits)
    _load_github_pull_requests = load_github_pull_requests(_extract_github_pull_requests)

    _extract_tasks = [
        _extract_github_repositories,
        _extract_github_branches,
        _extract_github_commits,
        _extract_github_pull_requests
    ]

    _load_tasks = [
        _load_github_repositories,
        _load_github_branches,
        _load_github_commits,
        _load_github_pull_requests
    ]

    start() >> _extract_tasks
    _load_tasks >> end()


main()
