import os
import sys
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def validate_files_types_changes(changed_files: list) -> None:
    """
    The `validate_files_types_changes` function checks for mixed file types in a list of changed files.
    It identifies Looker (.lkml) files and non-Looker files, as well as core and non-core dbt model files.
    If mixed file types are detected, it logs a message and comments on the pull request to alert the developer.
    If no mixed file types are found, it logs a message indicating that no combined changes were detected.

    Parameters:
    changed_files (list): A list of file paths that have been changed in the pull request.

    Returns:
    None
    """

    # Lookml files
    lkml_files = [file for file in changed_files if file.startswith("looker/")]
    non_lkml_files = [file for file in changed_files if not file.startswith("looker/")]

    lkml_count = len(lkml_files)
    non_lkml_count = len(non_lkml_files)

    if lkml_count > 0 and non_lkml_count > 0:
        message = (
            "\n\n🚨 Mixed file types detected in this PR:\n"
            f"  - Count of Looker (.lkml) files: {lkml_count}\n"
            f"  - Count of Non-Looker files: {non_lkml_count}\n"
            "\nPlease ensure all Looker changes are validated through the Looker Interface.\n"
        )
        log.info(message)
        comment_on_pr(comment_body=message)

    log.info("No combined .lkml and non-.lkml changes detected.")

    # dbt core files
    dbt_core_files = [
        file
        for file in changed_files
        if file.startswith(
            (
                "dbt/models/analytics/marts/core/",
                "dbt/models/transformation/intermediate/core/",
            )
        )
    ]
    dbt_all_files = [file for file in changed_files if file.startswith("dbt/models/")]

    dbt_core_count = len(dbt_core_files)
    dbt_all_count = len(dbt_all_files)
    dbt_non_core_count = dbt_all_count - dbt_core_count

    # either there are no dbt files modified, or all dbt files should be in core
    if dbt_non_core_count > 0 and dbt_core_count > 0:
        message = (
            "\n\n🚨 Mixed dbt models detected in this PR:\n"
            f"  - Count of core dbt models: {dbt_core_count}\n"
            f"  - Count of non-core dbt models: {dbt_non_core_count}\n"
            "\nPlease consider opening a dedicated PR for the core models.\n"
        )
        log.info(message)
        comment_on_pr(comment_body=message)

    log.info("No combined core and non-core changes detected.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        validate_files_types_changes(changed_files=changed_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument."
        )
        sys.exit(1)
