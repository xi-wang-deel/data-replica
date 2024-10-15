import csv
import json
import os
import sys
from collections import defaultdict
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def validate_directory_structure(changed_files: list, schema_structure: list) -> str:
    """
    Validates that no new directories are created outside of the predefined structure in
    the `schema_structure.csv`. For each file in the list of changed files, it checks
    whether the directory path aligns with the expected directory structure defined in the schema.

    If any files are found in directories that are not allowed, an error message is generated
    listing the problematic files and the reasons why the directory structure is invalid.
    The error message is formatted as a Markdown code block.

    Returns:
        str: A formatted error message listing all invalid files and their respective directory issues, or an empty
        string if no issues are found.
    """
    unexpected_files = {}
    expected_dirs = defaultdict(set)

    for schema in schema_structure:
        expected_dirs[schema["directory_db"]].add(schema["directory_domain"])
    expected_dirs = dict(expected_dirs)

    for file in changed_files:
        if file.startswith(tuple(expected_dirs.keys())):
            parts = file.split(os.sep)
            directory_db = os.sep.join(parts[:4])
            folder_name = os.sep.join(parts[4:5])

            if folder_name not in expected_dirs[directory_db]:
                unexpected_files[file] = f"folder {folder_name} should not be in {directory_db} path"

    if unexpected_files:
        sorted_by_keys = dict(sorted(unexpected_files.items()))
        error_message = "\n\nThe following files were created in a directory that is not allowed:"
        file_reason_str = "\n".join([f"    - {file} - {reason}" for file, reason in sorted_by_keys.items()])
        error_message += f"\n```\n{file_reason_str}\n```"
        return error_message

    return ""


def validate_schema_and_db(changed_files: list, schema_structure: list, manifest_path: str) -> str:
    """
    Ensures that SQL files write to the correct database and schema according to the directory structure and
    schema definitions in `schema_structure.csv`. This function compares the directory path of the changed files
    to the database and schema specified in the dbt manifest.

    If any files are found writing to an incorrect database or schema, error messages are generated listing
    the problematic files and their respective database or schema violations. The messages are formatted as
    Markdown code blocks.

    Args:
        changed_files (list): List of changed SQL files to validate.
        schema_structure (list): List of schema definitions from `schema_structure.csv`.
        manifest_path (str): Path to the dbt manifest file (`manifest.json`).

    Returns:
        str: A formatted error message listing all invalid files and their respective database or schema violations,
        or an empty string if no issues are found.
    """
    wrong_database = {}
    wrong_domain = {}
    message = ""

    db_schemas = defaultdict(set)
    domain_schemas = defaultdict(set)
    path_schemas = set()

    for row in schema_structure:
        db_schemas[row["database"]].add(row["schema"])
        domain_schemas[row["directory_domain"]].add(row["schema"])
        path_schemas.add(row["directory_db"])

    with open(manifest_path, "r") as file:
        manifest = json.load(file)

    for file in changed_files:
        if file.startswith(tuple(path_schemas)) and file.endswith(".sql"):
            parts = file.split(os.sep)
            file_db = os.sep.join(parts[2:3])
            domain = os.sep.join(parts[4:5])

            for node in manifest["nodes"].values():
                if "database" in node and "schema" in node:
                    if node["original_file_path"] == file[4:]:
                        node_db = node["database"].lower().split("_")[-1]
                        node_schema = node["schema"].lower()
                        if file_db != node_db:
                            wrong_database[file] = (
                                f"writes to {node_db} which is not the correct DB for files in `dbt/models/{file_db}`"
                            )
                        if node_schema not in domain_schemas[domain]:
                            wrong_domain[file] = f"file writes to {node_schema} which is not a valid {domain} schema"

    if wrong_database:
        wrong_database_sorted = dict(sorted(wrong_database.items()))
        wrong_database_lst = [f"{wd_file} - {wd_reason}" for wd_file, wd_reason in wrong_database_sorted.items()]
        wrong_database_str = "\n    - ".join(wrong_database_lst)
        message += (
            "\n\nThe following files write in schemas that are not allowed in the DB:"
            f"\n```\n    - {wrong_database_str}"
            "\n```"
        )

    if wrong_domain:
        wrong_domain_sorted = dict(sorted(wrong_domain.items()))
        wrong_domain_lst = [f"{wd_file} - {wd_reason}" for wd_file, wd_reason in wrong_domain_sorted.items()]
        wrong_domain_str = "\n    - ".join(wrong_domain_lst)
        message += (
            "\n\nThe following files write in schemas that are not allowed in the domain:"
            f"\n```\n    - {wrong_domain_str}"
            "\n```"
        )

    return message


def process_files(changed_files: list, is_ci: bool) -> None:
    """
    Main function that coordinates the validation checks for directory structure and database/schema consistency
    for the changed files.

    The function:
    - Loads the schema structure from a CSV file.
    - Validates that the changed files are in allowed directories using `validate_directory_structure`.
    - Ensures the files write to the correct databases and schemas using `validate_schema_and_db`.

    If any validation errors are found:
    - Logs the errors.
    - If running in CI, posts the error message as a comment on the pull request using `comment_on_pr`.
    - Exits the program with a non-zero status code.

    Args:
        changed_files (list): List of changed files to validate.
        is_ci (bool): Flag indicating whether the script is running in a Continuous Integration (CI) environment.
    """
    current_dir = os.path.dirname(os.path.abspath(__file__))
    abs_csv_path = os.path.join(current_dir, "schema_structure.csv")
    manifest_path = "dbt/target/manifest.json"

    # Load schema structure from CSV
    with open(abs_csv_path, mode="r", newline="", encoding="utf-8") as csvfile:
        reader = csv.reader(csvfile)
        headers = next(reader)
        schema_structure = [dict(zip(headers, row)) for row in reader]

    # Run validations and collect errors
    error_messages = ""

    dir_structure_errors = validate_directory_structure(changed_files=changed_files, schema_structure=schema_structure)
    if dir_structure_errors:
        error_messages += dir_structure_errors

    schema_db_errors = validate_schema_and_db(changed_files=changed_files, schema_structure=schema_structure,
                                              manifest_path=manifest_path)
    if schema_db_errors:
        error_messages += schema_db_errors

    # Log errors and exit if any issues found
    if error_messages:
        log.error(error_messages)
        if is_ci:
            comment_on_pr(comment_body=error_messages)
        sys.exit(1)
    else:
        log.info("All files passed directory structure and schema validation checks.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        is_ci = os.environ.get("CI", "false").lower() == "true"
        process_files(changed_files=changed_files, is_ci=is_ci)
    else:
        log.error("No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
