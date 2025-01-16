import os
import sys
import re
from orchestration.utils.logging_utils import log

# Define directories and their expected database variables
expected_db_for_dirs = {
    "dbt/models/analytics": "SNOWFLAKE_ANALYTICS_DB",
    "dbt/models/reporting": "SNOWFLAKE_ANALYTICS_DB",
    "dbt/models/data_science": "SNOWFLAKE_DATA_SCIENCE_DB",
    "dbt/models/outbound_integrations": "SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB",
    "dbt/models/people_analytics": "SNOWFLAKE_PEOPLE_ANALYTICS_DB",
    "dbt/models/customer_analytics": "SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB",
    "dbt/models/transformation": None,  # no database should be declared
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


def check_hardcoded_references(sql_content: str, file_name: str) -> str:
    """
    Checks if there are hardcoded SQL references in the form of 'object.object.object'
    in the SQL content, excluding commented lines, Jinja blocks, and URLs.
    Returns a message with the found hardcoded references; otherwise, returns None.
    """
    # Remove SQL comments (single-line and multi-line)
    single_line_comment_pattern = r"--.*"
    multi_line_comment_pattern = r"/\*.*?\*/"
    sql_without_comments = re.sub(single_line_comment_pattern, "", sql_content)
    sql_without_comments = re.sub(
        multi_line_comment_pattern, "", sql_without_comments, flags=re.DOTALL
    )

    # Remove Jinja blocks (both {% %} and {{ }} blocks)
    jinja_block_pattern = r"{%.*?%}|{{.*?}}"
    sql_without_comments_or_jinja = re.sub(
        jinja_block_pattern, "", sql_without_comments, flags=re.DOTALL
    )

    # Remove URLs (http and https patterns)
    url_and_string_pattern = r"https?://\S+|['\"].*?['\"]"
    sql_without_comments_jinja_urls = re.sub(
        url_and_string_pattern, "", sql_without_comments_or_jinja
    )

    # Regular expression to match hardcoded references in the format: object.object.object
    # Excludes those wrapped in single or double quotes
    hardcoded_pattern = r"\b(?<!['\"])\w+\.\w+\.\w+(?!['\"])\b"

    hardcoded_references = re.findall(
        hardcoded_pattern, sql_without_comments_jinja_urls
    )

    if hardcoded_references:
        unique_references = sorted(set(hardcoded_references))
        formatted_references = "\n".join(
            [f"        - {ref}" for ref in unique_references]
        )
        issue_message = "The following files contain `hardcoded SQL references`:"
        return issue_message, formatted_references
    return None, None


def check_correct_materialization_type(sql_content: str) -> str | None:
    """
    Checks if the sql transformation is light: no joins, distinct, where, lateral, group by, having, window function,
    qualify, union, unpivot. If it is the case then the model should be materialized as a view.
    """

    view_materialization_pattern = r"materialized\s*=\s*'view'"
    table_materialization_pattern = r"materialized\s*=\s*'table'"
    join_pattern = r"\bjoin\s"
    distinct_pattern = r"\bdistinct\s"
    where_pattern = r"\bwhere\s"
    lateral_pattern = r"\blateral\s"
    group_by_pattern = r"\bgroup by\s|\b\.group_by\("
    having_pattern = r"\bhaving\s"
    over_partition_by_pattern = r"over\s*\(partition\s+by"
    qualify_pattern = r"\bqualify\s"
    union_pattern = r"\bunion\s"
    select_pattern = r"\bselect\s"
    unpivot_pattern = r"\bunpivot\s"

    is_light_transformation = (len(re.findall(select_pattern, sql_content, flags=re.IGNORECASE)) >= 1
                               and not (
                re.search(join_pattern, sql_content)
                or re.search(distinct_pattern, sql_content)
                or re.search(lateral_pattern, sql_content)
                or re.search(group_by_pattern, sql_content)
                or re.search(having_pattern, sql_content)
                or re.search(over_partition_by_pattern, sql_content)
                or re.search(qualify_pattern, sql_content)
                or re.search(union_pattern, sql_content)
                or re.search(unpivot_pattern, sql_content)
            ))

    if (re.search(table_materialization_pattern, sql_content) and is_light_transformation
            and not re.search(where_pattern, sql_content)):
        return "The following sql files contain light transformations that should be materialized as views"
    if not is_light_transformation and re.search(view_materialization_pattern, sql_content):
        return "The following sql files contain complex transformations that should not be materialized as views"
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
    Initial step to remove post hook patterns as this is permitted to include double quotes.
    Returns a message if found; otherwise, returns None.
    """
    post_hook_pattern = r'post_hook\s*=\s*(\[.*?\]|".*?")\s*,?\s*'
    modified_sql = re.sub(post_hook_pattern, "", sql_content, flags=re.DOTALL)

    config_pattern = r"{{\s*config\([^\)]*\)\s*}}"
    ref_pattern = r"{{\s*ref\([^\)]*\)\s*}}"

    config_blocks = re.findall(config_pattern, modified_sql)
    ref_blocks = re.findall(ref_pattern, modified_sql)

    for block in config_blocks + ref_blocks:
        if '"' in block:
            return (
                "The following models contain `double quotes` in config or ref blocks"
            )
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


def check_md_title(file: str) -> str | None:
    """
    Checks if the title in the MD file matches the filename.
    """
    with open(file, "r") as f:
        md_first_line_content = f.readline().replace("#", "").strip()
    if md_first_line_content != os.path.splitext(os.path.basename(file))[0]:
        return "The following `.md` files are missing a first line title containing the model name"
    return None


def check_sql_first_comment(file: str) -> str | None:
    """
    Checks if the title in the first comment of the SQL file the filename.
    """
    with open(file, "r") as f:
        sql_first_line_content = (
            f.readline().replace("-", "").replace(".sql", "").strip()
        )
    if sql_first_line_content != os.path.splitext(os.path.basename(file))[0]:
        return "The following `.sql` files are missing a first line comment containing the model name"
    return None


def run_sql_file_syntax_checks(sql_content: str, file: str):
    """
    Loop through functions and execute for syntax validation.
    This is the function to specify your checks to run and the alerting message.
    There is an additional check for env var specification.
    The output of this will store the offending files with the given issue message.
    """
    issues = []

    checks = [
        check_missing_materialized,
        check_missing_schema,
        check_double_quotes_in_config_or_ref,
        check_incremental_transient,
        check_correct_materialization_type,
    ]

    for check_function in checks:
        issue = check_function(sql_content)
        if issue:
            issues.append(f"{issue}")

    directory = next(
        (dir_name for dir_name in expected_db_for_dirs if file.startswith(dir_name)),
        None,
    )
    if directory:
        expected_db = expected_db_for_dirs[directory]
        db_issue = check_database_declaration(sql_content, expected_db)
        if db_issue:
            issues.append(db_issue)

    sql_first_comment_issue = check_sql_first_comment(file=file)
    if sql_first_comment_issue:
        issues.append(f"{sql_first_comment_issue}")

    return issues


def run_sql_file_syntax_checks_with_details(sql_content: str, file: str):
    """
    Loop through functions and execute for syntax validation.
    This function specifies checks for hardcoded references and returns issues with details.
    The output will store the offending files with the given issue message and details.
    """
    issues_with_details = []

    # List of issue check functions without specific error messages
    checks_with_details = [
        check_hardcoded_references,
    ]

    # Execute each check and append issues with details
    for check_function in checks_with_details:
        issue_message, details = check_function(sql_content, file)
        if issue_message and details:
            issues_with_details.append((issue_message, details, file))

    return issues_with_details


def process_files(
        changed_files: list, file_paths: list, excluded_prefix_patterns: list
):
    """
    Processes SQL and YAML files in a dbt project to identify and log configuration issues.

    Args:
        changed_files (list): A list of files that have been modified.
        file_paths (list): A list of paths to check for relevant files.
        excluded_prefix_patterns (list): Patterns to exclude specific files from processing.

    Returns:
        None: The function logs issues found in the files and exits with an error code if issues are present.
    """
    message = ""
    issue_to_files = {}  # Dictionary to map issues to the list of files with that issue
    issue_with_details = {}  # Dictionary to map issues that contain sub-details
    processed_models = set()
    for file in changed_files:
        if file.startswith(tuple(file_paths)) and not file.startswith(
                tuple(excluded_prefix_patterns)
        ):

            # process SQL files
            if file.endswith((".sql", ".yml")):
                model_name = os.path.splitext(os.path.basename(file))[0]

                if model_name in processed_models:
                    continue
                processed_models.add(model_name)

                # Process the corresponding SQL file (if it's a SQL file or a related YML file)
                if file.endswith(".sql"):
                    sql_file_path = file
                else:
                    sql_file_path = file.replace(".yml", ".sql").replace(
                        "_model_descriptions/", ""
                    )
                if not os.path.exists(sql_file_path):
                    continue  # Skip if the SQL file does not exist

                with open(sql_file_path, "r") as sql_file:
                    sql_content = sql_file.read()

                    # Check for issues
                    issues = run_sql_file_syntax_checks(sql_content, sql_file_path)
                    issues_with_details = run_sql_file_syntax_checks_with_details(
                        sql_content, sql_file_path
                    )

                    # Add the issues to the issue_to_files dictionary
                    for issue in issues:
                        if issue not in issue_to_files:
                            issue_to_files[issue] = []
                        issue_to_files[issue].append(sql_file_path)

                    # Aggregate and organize issues with their respective files and details
                    for issue_message, details, file in issues_with_details:
                        if issue_message not in issue_with_details:
                            issue_with_details[issue_message] = {}
                        if file not in issue_with_details[issue_message]:
                            issue_with_details[issue_message][file] = []
                        issue_with_details[issue_message][file].append(details)

            # process MD files that are field descriptions
            if "/_field_descriptions/" in file and file.endswith(".md"):
                issue = check_md_title(file=file)
                if issue:
                    if issue not in issue_to_files:
                        issue_to_files[issue] = []
                    issue_to_files[issue].append(file)

    # Log the error and list issues with their respective files
    if issue_to_files:
        issue_messages = []
        for issue, files in issue_to_files.items():
            file_list_str = "\n    - ".join(set(files))
            issue_messages.append(f"{issue}:\n```\n    - {file_list_str}\n```")

        issue_output = "\n\n" + "\n\n".join(issue_messages)
        message += issue_output

    if issue_with_details:
        for issue, file_details in issue_with_details.items():
            first_file = True  # Flag to track the first file for this issue
            for file, references in file_details.items():
                if first_file:
                    message += f"\n\n{issue}\n```\n"  # Add issue at the top for the first file only
                    first_file = False

                nested_references = "\n    - ".join(set(references))
                message += f"   - {file}\n{nested_references}\n"

            message += "```"

    if issue_to_files:
        log.error(message)
        sys.exit(1)
    else:
        log.info("No dbt configuration issues found.")


def check_files(changed_files: list):
    """
    Check modified SQL files in specified dbt model directories for configuration issues.
    This function filters the changed files to include only relevant dbt model files
    and excludes deprecated directories. It then processes these files to identify
    any configuration issues.

    Args:
        changed_files (list): Modified files to check.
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
    excluded_deprecated_patterns = [
        path for path in changed_files if
        (("/_deprecated/" in path) or ("/customer_analytics/" in path))
    ]
    process_files(changed_files, file_paths, excluded_deprecated_patterns)


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        check_files(changed_files=changed_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument."
        )
        sys.exit(1)
