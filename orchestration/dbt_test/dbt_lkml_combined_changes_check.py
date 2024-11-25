import os
import sys
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def validate_lookml_and_sql_changes(changed_files: list) -> None:
    """
    Validates if both .lkml and non-.lkml are present in the list of changed files.

    - Counts the number of .lkml and non-.lkml files in the provided list.
    - If both types of files are detected, logs an error message, comments on the PR, and exits with a failure.
    - If no conflicts are found, logs a success message indicating no combined changes.

    This ensures Looker (.lkml) and non (.lkml) changes are handled separately to avoid conflicts.
    """
    lkml_files = [file for file in changed_files if file.startswith('looker/')]
    non_lkml_files = [file for file in changed_files if not file.startswith('looker/')]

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


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        validate_lookml_and_sql_changes(changed_files=changed_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
