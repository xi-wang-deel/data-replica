import os
import sys
from orchestration.utils.logging_utils import log


def dbt_model_docs_test(changed_files: list):
    """
    Tests that
        - for every .sql file in data/dbt/models/transformation/staging, there exists a .md and .yml file.
        - for every .sql file in analytics/marts or transformation/intermediate, there exists a .yml file.
        - all md files are in _field_descriptions folder.
        - all yml files are in _model_descriptions folder.

    Two nested functions:
        - check_yml_model_config()
        - check_doc_files()
    """
    missing_docs = []
    missing_models = []
    wrong_path_doc = []
    staging_path = "dbt/models/transformation/staging"
    intermediate_path = "dbt/models/transformation/intermediate"
    marts_path = "dbt/models/analytics/marts"
    target_paths = [staging_path, intermediate_path, marts_path]
    dbt_model_path = "dbt/models/"
    excluded_suffix_patterns = [
        "sources.yaml",
        "sources.yml",
        "common_fields.md",
        "dbt/models/groups.yml",
        "README.md",
    ]
    excluded_prefix_patterns = [
        "dbt/models/transformation/staging/braze/",
        "dbt/models/transformation/staging/paid_platforms/",
        "dbt/models/transformation/staging/test_schema_",

    ]
    excluded_deprecated_patterns = [
        "/_deprecated/",
    ]
    excluded_deprecated_patterns = [
        "/_deprecated/",
    ]

    def check_doc_files(file, expected_parent_dir: str):
        """
        Validates the location and corresponding SQL file for a given documentation file.

        This function checks the following:
            - Ensures that the documentation file is located in the expected parent directory.
            - If the file is in the correct directory, it checks for the existence of a corresponding
            SQL file with the same base name.
                - If the SQL file is missing, the file path is added to the `missing_models` list.
            - If the file is not in the expected directory, the file path is added to the `wrong_path_doc` list.
        """
        file_dir = os.path.dirname(file)
        file_parent_dir = os.path.basename(file_dir)
        if file_parent_dir == expected_parent_dir:
            file_name = os.path.splitext(os.path.basename(file))[0]
            sql_file = os.path.join(os.path.dirname(file_dir), file_name + ".sql")
            if not os.path.isfile(sql_file):
                missing_models.append(sql_file)
        else:
            wrong_path_doc.append(file)

    processed_models = set()

    for file in changed_files:
        if not (
            file.startswith(tuple(excluded_prefix_patterns)) or
            file.endswith(tuple(excluded_suffix_patterns)) or
            any(deprecated_pattern in file for deprecated_pattern in excluded_deprecated_patterns)
        ):
            if file.endswith(tuple([".sql", ".md", ".yml"])) and file.startswith(tuple(target_paths)):
                base_name = os.path.splitext(os.path.basename(file))[0]
                dir_name = os.path.dirname(file).replace("/_model_descriptions", "").replace("/_field_descriptions", "")

                if base_name in processed_models:
                    continue
                processed_models.add(base_name)

                if file.startswith(staging_path):
                    md_file = os.path.join(dir_name, "_field_descriptions", f"{base_name}.md")
                    yml_file = os.path.join(dir_name, "_model_descriptions", f"{base_name}.yml")

                    if not os.path.isfile(md_file):
                        missing_docs.append(md_file)

                    if not os.path.isfile(yml_file):
                        missing_docs.append(yml_file)

                elif file.startswith(intermediate_path) or file.startswith(marts_path):
                    # Check for .yml file in intermediate and marts paths
                    yml_file = os.path.join(dir_name, "_model_descriptions", f"{base_name}.yml")

                    if not os.path.isfile(yml_file):
                        missing_docs.append(yml_file)

            if file.endswith(".md") and file.startswith(dbt_model_path):
                check_doc_files(file=file, expected_parent_dir="_field_descriptions")

            if (file.endswith(".yml") or file.endswith(".yaml")) and file.startswith(dbt_model_path):
                check_doc_files(file=file, expected_parent_dir="_model_descriptions")

    message = ""

    if missing_docs:
        missing_docs.sort()
        missing_docs_str = "\n    - ".join(missing_docs)
        md_message = (
            "\n\nBased on the SQL files you changed, the following are missing:"
            f"\n```\n    - {missing_docs_str}\n```"
        )
        message += md_message

    if wrong_path_doc:
        wrong_path_doc.sort()
        wrong_path_doc_str = "\n    - ".join(wrong_path_doc)
        wpd_message = (
            "\n\nEnsure that .yml files are in `_model_descriptions` "
            "and .md files are in `_field_descriptions` folders:"
            f"\n```\n    - {wrong_path_doc_str}"
            "\n```"
        )
        message += wpd_message

    if missing_models:
        missing_models.sort()
        missing_models_str = "\n    - ".join(missing_models)
        mm_message = (
            "\n\nBased on the docs, we expected the models below but we couldn't find them:"
            f"\n```\n    - {missing_models_str}"
            "\n```"
        )
        message += mm_message

    if missing_docs or missing_models or wrong_path_doc:
        log.error(message)
        sys.exit(1)
    else:
        log.info("All necessary documentation files are present.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        dbt_model_docs_test(changed_files=changed_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
