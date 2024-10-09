import os
import sys
import re
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr

# Define directories and their expected database variables
expected_db_for_dirs = {
    'dbt/models/analytics': 'SNOWFLAKE_ANALYTICS_DB',
    'dbt/models/reporting': 'SNOWFLAKE_ANALYTICS_DB',
    'dbt/models/data_science': 'SNOWFLAKE_DATA_SCIENCE_DB',
    'dbt/models/outbound_integrations': 'SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB',
    'dbt/models/people_analytics': 'SNOWFLAKE_PEOPLE_ANALYTICS_DB',
    'dbt/models/customer_analytics': 'SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB',
    'dbt/models/transformation': None  # no database should be declared
}


def check_missing_schema(sql_content: str) -> str:
    """
    Checks if the 'schema' configuration is missing in the SQL content.
    Returns a message if missing; otherwise, returns None.
    """
    schema_pattern = r"schema\s*=\s*['\"][^'\"]+['\"]"
    if not re.search(schema_pattern, sql_content):
        return "The following files are `missing schema`"
    return None


def check_missing_materialized(sql_content: str) -> str:
    """
    Checks if the 'materialized' configuration is missing in the SQL content.
    Returns a message if missing; otherwise, returns None.
    """
    materialized_pattern = r"materialized\s*=\s*['\"][^'\"]+['\"]"
    if not re.search(materialized_pattern, sql_content):
        return "The following files are `missing materialized`"
    return None


# Function to check for double quotes in config/ref blocks
def check_double_quotes_in_config_or_ref(sql_content: str) -> str:
    """
    Checks for the presence of double quotes in config or ref blocks in the SQL content.
    Returns a message if found; otherwise, returns None.
    """
    config_pattern = r"{{\s*config\([^\)]*\)\s*}}"
    ref_pattern = r"{{\s*ref\([^\)]*\)\s*}}"
    config_blocks = re.findall(config_pattern, sql_content)
    ref_blocks = re.findall(ref_pattern, sql_content)
    for block in config_blocks + ref_blocks:
        if '"' in block:
            return "The following models contain double quotes in config or ref blocks"
    return None


def check_database_declaration(file_content: str, expected_db: str) -> str:
    """
    Checks if the database declaration matches the expected environment variable.
    Returns a message if there's a discrepancy; otherwise, returns None.
    """
    db_match = re.search(r"database\s*=\s*env_var\s*\(\s*'(.+?)'\s*\)", file_content)
    if expected_db:
        if not db_match or db_match.group(1) != expected_db:
            return (
                f"The following files expected {expected_db} env variable, "
                f"{db_match.group(1) + ' present' if db_match else 'no database declared'}"
            )
    else:
        if db_match:
            return "The following files should not have an env variable specified"
    return None


def check_incremental_transient(file_content: str) -> str:
    """
    Checks for the presence of 'materialized = incremental' and ensures 'transient = false' in the file content.
    Returns a message if 'transient' is missing; otherwise, returns None.
    """
    materialized_match = re.search(r"materialized\s*=\s*'incremental'", file_content)
    transient_match = re.search(r"transient\s*=\s*(false|False)", file_content)
    if materialized_match and not transient_match:
        return "The following incremental models require `transient = false`"
    return None


def process_sql_files(changed_files: list, file_paths: list, excluded_prefix_patterns: list, is_ci: bool):
    """
    Processes SQL and YAML files in a dbt project to identify and log configuration issues.

    Args:
        changed_files (list): A list of files that have been modified.
        file_paths (list): A list of paths to check for relevant files.
        excluded_prefix_patterns (list): Patterns to exclude specific files from processing.
        is_ci (bool): A flag indicating whether the process is running in a continuous integration (CI) environment.

    Returns:
        None: The function logs issues found in the files and exits with an error code if issues are present.
    """
    message = ""
    issue_to_files = {}  # Dictionary to map issues to the list of files with that issue
    processed_models = set()

    for file in changed_files:
        if (
                file.startswith(tuple(file_paths))
                and file.endswith(('.sql', '.yml'))
                and not file.startswith(tuple(excluded_prefix_patterns))
        ):
            model_name = os.path.splitext(os.path.basename(file))[0]

            if model_name in processed_models:
                continue
            processed_models.add(model_name)

            # Process the corresponding SQL file (if it's a SQL file or a related YML file)
            sql_file_path = file if file.endswith('.sql') else file.replace('.yml', '.sql')
            if not os.path.exists(sql_file_path):
                continue  # Skip if the SQL file does not exist

            with open(sql_file_path, "r") as sql_file:
                sql_content = sql_file.read()

                issues = []

                # Check if 'schema' is missing
                missing_materialized_issue = check_missing_materialized(sql_content)
                if missing_materialized_issue:
                    issues.append(missing_materialized_issue)

                # Check if 'materialized' is missing
                missing_schema_issue = check_missing_schema(sql_content)
                if missing_schema_issue:
                    issues.append(missing_schema_issue)

                # Check for double quotes in config/ref blocks
                double_quotes_issue = check_double_quotes_in_config_or_ref(sql_content)
                if double_quotes_issue:
                    issues.append(double_quotes_issue)

                # Check for materialized='incremental' and transient=false
                incremental_issue = check_incremental_transient(sql_content)
                if incremental_issue:
                    issues.append(incremental_issue)

                # Validate database declaration based on directory
                directory = next((dir_name for dir_name in expected_db_for_dirs if file.startswith(dir_name)), None)
                if directory:
                    expected_db = expected_db_for_dirs[directory]
                    db_issue = check_database_declaration(sql_content, expected_db)
                    if db_issue:
                        issues.append(db_issue)

                # Add the issues to the issue_to_files dictionary
                for issue in issues:
                    if issue not in issue_to_files:
                        issue_to_files[issue] = []
                    issue_to_files[issue].append(file)

    # Log the error and list issues with their respective files
    if issue_to_files:
        issue_messages = []
        for issue, files in issue_to_files.items():
            file_list_str = "\n    - ".join(files)
            issue_messages.append(f"{issue}:\n    - {file_list_str}")

        issue_output = (
            "\n\n" +
            "\n\n".join(issue_messages)
        )
        log.error(issue_output)
        message += issue_output

    if issue_to_files:
        if is_ci:
            comment_on_pr(comment_body=message)
        sys.exit(1)
    else:
        log.info("No dbt configuration issues found.")


def check_sql_file(changed_files: list, is_ci: bool):
    """
    Check modified SQL files in specified dbt model directories for configuration issues.

    This function filters the changed files to include only relevant dbt model files
    and excludes deprecated directories. It then processes these files to identify
    any configuration issues.

    Args:
        changed_files (list): Modified files to check.
        is_ci (bool): Flag to indicate if running in a CI environment.
    """
    file_paths = [
        "dbt/models/transformation/",
        "dbt/models/analytics/",
        "dbt/models/reporting/",
        "dbt/models/data_science/",
        "dbt/models/outbound_integrations/",
        "dbt/models/people_analytics/",
        "dbt/models/customer_analytics/",
    ]
    excluded_prefix_patterns = [
        "dbt/models/analytics/_deprecated/",
        "dbt/models/transformation/_deprecated/",
        "dbt/models/outbound_integrations/_deprecated/",
        "dbt/models/people_analytics/_deprecated/",
        "dbt/models/reporting/_deprecated/",
        "dbt/models/customer_analytics/_deprecated/",
    ]

    process_sql_files(changed_files, file_paths, excluded_prefix_patterns, is_ci)


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        is_ci = os.environ.get("CI", "false").lower() == "true"
        check_sql_file(changed_files=changed_files, is_ci=is_ci)
    else:
        log.error("No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
