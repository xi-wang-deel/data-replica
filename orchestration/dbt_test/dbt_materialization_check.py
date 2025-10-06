import os
import sys
import re
from orchestration.utils.logging_utils import log
from orchestration.dbt_test.utils import check_files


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


def get_issues_from_checks_to_apply(sql_content: str):
    """
    Loop through functions and execute for syntax validation.
    This is the function to specify your checks to run and the alerting message.
    The output of this will store the offending files with the given issue message.
    """
    issues = []

    checks = [
        check_correct_materialization_type,
    ]

    for check_function in checks:
        issue = check_function(sql_content)
        if issue:
            issues.append(f"{issue}")
    return issues


def process_files(
        changed_files: list, file_paths: list, excluded_prefix_patterns: list
):
    """
    Processes SQL files in a dbt project to identify and log configuration issues.

    Args:
        changed_files (list): A list of files that have been modified.
        file_paths (list): A list of paths to check for relevant files.
        excluded_prefix_patterns (list): Patterns to exclude specific files from processing.

    Returns:
        None: The function logs issues found in the files and exits with an error code if issues are present.
    """
    message = ""
    issue_to_files = {}  # Dictionary to map issues to the list of files with that issue
    processed_models = set()
    excluded_prefix_patterns = excluded_prefix_patterns + ["dbt/models/outbound_integrations/slack_alerts/"]
    for file in changed_files:
        if file.startswith(tuple(file_paths)) and not file.startswith(
                tuple(excluded_prefix_patterns)
        ):

            if file.endswith((".sql")):
                model_name = os.path.splitext(os.path.basename(file))[0]

                if model_name in processed_models:
                    continue
                processed_models.add(model_name)

                with open(file, "r") as sql_file:
                    sql_content = sql_file.read()
                    issues = get_issues_from_checks_to_apply(sql_content)
                    for issue in issues:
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
        log.error(message)
        sys.exit(1)
    else:
        log.info("No dbt configuration issues found.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        check_files(changed_files=changed_files, process_files_fn=process_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument."
        )
        sys.exit(1)
