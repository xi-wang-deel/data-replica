from collections import defaultdict
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr
import csv
import json
import os
import sys


def dbt_schema_test(changed_files: list, is_ci: bool):
    """
    This tests add the following schema tests
    Based on the file path
        - Checks that the file writes to the correct DB. For example, a file in dbt/model/transformation does not write
            to the ANALYTICS DB
        - Checks that file writes to the correct schema based on the domain. For example, a file in the finance domain
            doesn't write to EOR schema.
    """
    current_dir = os.path.dirname(os.path.abspath(__file__))
    abs_csv_path = os.path.join(current_dir, "schema_structure.csv")
    manifest_path = "dbt/target/manifest.json"
    wrong_database = {}
    wrong_domain = {}
    message = ""

    with open(manifest_path, "r") as file:
        manifest = json.load(file)

    with open(abs_csv_path, mode="r", newline="", encoding="utf-8") as csvfile:
        reader = csv.reader(csvfile)
        headers = next(reader)
        schema_structure = [dict(zip(headers, row)) for row in reader]

    db_schemas = defaultdict(set)
    domain_schemas = defaultdict(set)
    path_schemas = set()

    for row in schema_structure:
        db_schemas[row["database"]].add(row["schema"])
        domain_schemas[row["directory_domain"]].add(row["schema"])
        path_schemas.add(row["directory_db"])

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
        wd_message = (
            "\n\nThe following files write in schemas that are not allowed in the DB:\n"
            f"\n```\n    - {wrong_database_str}"
            "\n```"
        )
        log.error(wd_message)
        message += wd_message

    if wrong_domain:
        wrong_domain_sorted = dict(sorted(wrong_domain.items()))
        wrong_domain_lst = [f"{wd_file} - {wd_reason}" for wd_file, wd_reason in wrong_domain_sorted.items()]
        wrong_domain_str = "\n    - ".join(wrong_domain_lst)
        wdm_message = (
            "\n\nThe following files write in schemas that are not allowed in the domain:\n"
            f"\n```\n    - {wrong_domain_str}"
            "\n```"
        )
        log.error(wdm_message)
        message += wdm_message

    if wrong_database or wrong_domain:
        if is_ci:
            comment_on_pr(comment_body=message)
        sys.exit(1)
    else:
        log.info("All files write to the correct schemas and databases!")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        is_ci = os.environ.get("CI", "false").lower() == "true"
        dbt_schema_test(changed_files=changed_files, is_ci=is_ci)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
