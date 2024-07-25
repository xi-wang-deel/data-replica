from orchestration.utils.logging_utils import log
from collections import defaultdict
import csv
import os
import sys


def test_expected_dirs(changed_files: list) -> None:
    """
    Ensures that no new dirs are created based on structure defined in schema_structure.csv
    """
    unexpected_files = {}
    current_dir = os.path.dirname(os.path.abspath(__file__))
    abs_csv_path = os.path.join(current_dir, "schema_structure.csv")
    with open(abs_csv_path, mode="r", newline="", encoding="utf-8") as csvfile:
        reader = csv.reader(csvfile)
        headers = next(reader)
        schema_structure = [dict(zip(headers, row)) for row in reader]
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
        log.error("\n\nThe following files were created in a directory that is not allowed:\n")
        for file, reason in sorted_by_keys.items():
            log.info(f"{file} - {reason}")
        sys.exit(1)

    else:
        log.info("all the added/changed files followed our folder structure.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    changed_files = changed_files_str.split()
    test_expected_dirs(changed_files=changed_files)
