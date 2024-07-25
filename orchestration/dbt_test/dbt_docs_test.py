from orchestration.utils.logging_utils import log
import os
import sys


def dbt_model_docs_test(changed_files: list):
    """
    Tests that
        - for every .sql file in data/dbt/models/transformation/staging, there exists a .md and .yml file.
        - all md files are in _field_descriptions folder.
        - all yml files are in _model_descriptions folder.
        - There is a corresponding sql file for all md or yml files.
    """
    missing_docs = []
    missing_models = []
    wrong_path_doc = []
    staging_path = "dbt/models/transformation/staging"
    dbt_model_path = "dbt/models/"
    excluded_suffix_patterns = [
        "sources.yaml",
        "sources.yml",
        "common_fields.md",
    ]
    excluded_prefix_patterns = [
        "dbt/models/transformation/staging/paid_platforms",
    ]

    def check_doc_files(file, expected_parent_dir: str):
        file_dir = os.path.dirname(file)
        file_parent_dir = os.path.basename(file_dir)
        if file_parent_dir == expected_parent_dir:
            file_name = os.path.splitext(os.path.basename(file))[0]
            sql_file = os.path.join(os.path.dirname(file_dir), file_name + ".sql")
            if not os.path.isfile(sql_file):
                missing_models.append(sql_file)
        else:
            wrong_path_doc.append(file)

    for file in changed_files:
        if not (file.startswith(tuple(excluded_prefix_patterns)) or file.endswith(tuple(excluded_suffix_patterns))):
            if file.endswith(".sql") and file.startswith(staging_path):
                base_name = os.path.basename(file).replace(".sql", "")
                dir_name = os.path.dirname(file)
                md_file = os.path.join(dir_name, "_field_descriptions", f"{base_name}.md")
                yml_file = os.path.join(dir_name, "_model_descriptions", f"{base_name}.yml")

                if not os.path.isfile(md_file):
                    missing_docs.append(md_file)
                if not os.path.isfile(yml_file):
                    missing_docs.append(yml_file)

            elif file.endswith(".md") and file.startswith(dbt_model_path):
                check_doc_files(file=file, expected_parent_dir="_field_descriptions")

            elif (file.endswith(".yml") or file.endswith(".yaml")) and file.startswith(dbt_model_path):
                check_doc_files(file=file, expected_parent_dir="_model_descriptions")

    if missing_docs:
        missing_docs.sort()
        missing_docs_str = "\n    - ".join(missing_docs)
        log.error(f"\n\nBased on the SQL files you changed, the following are missing:\n    - {missing_docs_str}\n")

    if wrong_path_doc:
        wrong_path_doc.sort()
        wrong_path_doc_str = "\n    - ".join(wrong_path_doc)
        log.error(
            "\n\nThe following docs are not in the correct folder"
            "\nEnsure that .yml files are in _model_descriptions and .md files are in _field_descriptions folders."
            f"\n    - {wrong_path_doc_str}"
            "\n"
        )

    if missing_models:
        missing_models.sort()
        missing_models_str = "\n    - ".join(missing_models)
        log.error(
            f"\n\nBased on the docs, we expected the models below but we couldn't find them\n    - {missing_models_str}"
            "\n"
        )

    if missing_docs or missing_models or wrong_path_doc:
        sys.exit(1)
    else:
        log.info("All necessary documentation files are present.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    changed_files = changed_files_str.split()
    dbt_model_docs_test(changed_files=changed_files)
