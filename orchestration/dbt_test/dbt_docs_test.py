import os
import sys
import yaml
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def dbt_model_docs_test(changed_files: list, is_ci: bool):
    """
    Tests that
        - for every .sql file in data/dbt/models/transformation/staging, there exists a .md and .yml file.
        - for every .sql file in analytics/marts or transformation/intermediate, there exists a .yml file.
        - all md files are in _field_descriptions folder.
        - all yml files are in _model_descriptions folder.
        - all yml files must have a single model defined
        - all yml model definitions need to align with the model name (yml file name)
        - There is a corresponding sql file for all md or yml files.

    Two nested functions:
        - check_yml_model_config()
        - check_doc_files()
    """
    missing_docs = []
    missing_models = []
    wrong_path_doc = []
    multi_model_yml = []
    yml_with_wrong_name = []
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
        "dbt/models/transformation/staging/paid_platforms",
        "dbt/models/transformation/staging/braze/",
        "dbt/models/analytics/_deprecated/",
        "dbt/models/transformation/_deprecated/",
        "dbt/models/reporting/_deprecated/",
        "dbt/models/outbound_integrations/_deprecated/",
        "dbt/models/people_analytics/_deprecated/",
    ]

    def check_yml_model_config(yml_file):
        """
        Validates the structure and naming of a YAML file used for dbt model documentation.

        This function checks the following:
            - If the YAML file contains multiple model definitions, it adds the file to the `multi_model_yml` list.
            - If the YAML file contains a single model definition, it verifies that the model's name matches the
            base name of the YAML file.
                - If the names do not match, the file is added to the `yml_with_wrong_name` list.
            - If the YAML file contains no model definitions, it adds the file to the `wrong_path_doc` list.
        """
        # Check if the file exists before trying to open it
        if not os.path.isfile(yml_file):
            return

        try:
            with open(yml_file, "r") as yml_file_:
                model_config = yaml.safe_load(yml_file_)
            if model_config is None:
                return
        except yaml.YAMLError:
            return

        models = model_config.get('models', [])
        model_count = len(models)

        if model_count > 1:
            multi_model_yml.append(yml_file)

        elif model_count == 1:
            model_name = models[0].get('name', '')
            yml_base_name = os.path.splitext(os.path.basename(yml_file))[0]

            if model_name != yml_base_name:
                yml_with_wrong_name.append(yml_file)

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

    for file in changed_files:
        if not (file.startswith(tuple(excluded_prefix_patterns)) or file.endswith(tuple(excluded_suffix_patterns))):
            if file.endswith(".sql") and file.startswith(tuple(target_paths)):
                base_name = os.path.basename(file).replace(".sql", "")
                dir_name = os.path.dirname(file)

                if file.startswith(staging_path):
                    # Check for both .md and .yml files in the staging path
                    md_file = os.path.join(dir_name, "_field_descriptions", f"{base_name}.md")
                    yml_file = os.path.join(dir_name, "_model_descriptions", f"{base_name}.yml")

                    if not os.path.isfile(md_file):
                        missing_docs.append(md_file)

                    if not os.path.isfile(yml_file):
                        missing_docs.append(yml_file)
                    elif os.path.isfile(yml_file):
                        check_yml_model_config(yml_file=yml_file)

                elif file.startswith(intermediate_path) or file.startswith(marts_path):
                    # Check for .yml file in intermediate and marts paths
                    yml_file = os.path.join(dir_name, "_model_descriptions", f"{base_name}.yml")

                    if not os.path.isfile(yml_file):
                        missing_docs.append(yml_file)
                    elif os.path.isfile(yml_file):
                        check_yml_model_config(yml_file=yml_file)

            elif file.endswith(".md") and file.startswith(dbt_model_path):
                check_doc_files(file=file, expected_parent_dir="_field_descriptions")

            elif (file.endswith(".yml") or file.endswith(".yaml")) and file.startswith(dbt_model_path):
                check_doc_files(file=file, expected_parent_dir="_model_descriptions")
                check_yml_model_config(yml_file=file)

    message = ""

    if yml_with_wrong_name:
        yml_with_wrong_name.sort()
        yml_with_wrong_name_str = "\n    - ".join(yml_with_wrong_name)
        ywn_message = (
            "\n\nThe following YML files contain incorrect model names:"
            f"\n```\n    - {yml_with_wrong_name_str}"
            "\n```"
        )
        message += ywn_message
        log.error(ywn_message)

    if multi_model_yml:
        multi_model_yml.sort()
        multi_model_yml_str = "\n    - ".join(multi_model_yml)
        mmy_message = (
            "\n\nThe following YML files have multiple models defined, limit this to one model:"
            f"\n```\n    - {multi_model_yml_str}"
            "\n```"
        )
        message += mmy_message
        log.error(mmy_message)

    if missing_docs:
        missing_docs.sort()
        missing_docs_str = "\n    - ".join(missing_docs)
        md_message = (
            "\n\nBased on the SQL files you changed, the following are missing:"
            f"\n```\n    - {missing_docs_str}\n```"
        )
        message += md_message
        log.error(md_message)

    if wrong_path_doc:
        wrong_path_doc.sort()
        wrong_path_doc_str = "\n    - ".join(wrong_path_doc)
        wpd_message = (
            "\n\nThe following docs are not in the correct folder"
            "\nEnsure that .yml files are in _model_descriptions and .md files are in _field_descriptions folders:"
            f"\n```\n    - {wrong_path_doc_str}"
            "\n```"
        )
        message += wpd_message
        log.error(wpd_message)

    if missing_models:
        missing_models.sort()
        missing_models_str = "\n    - ".join(missing_models)
        mm_message = (
            "\n\nBased on the docs, we expected the models below but we couldn't find them:"
            f"\n```\n    - {missing_models_str}"
            "\n```"
        )
        message += mm_message
        log.error(mm_message)

    if missing_docs or missing_models or wrong_path_doc or multi_model_yml or yml_with_wrong_name:
        if is_ci:
            comment_on_pr(comment_body=message)
        sys.exit(1)
    else:
        log.info("All necessary documentation files are present.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        # Check if we're running in a CI environment
        is_ci = os.environ.get("CI", "false").lower() == "true"
        dbt_model_docs_test(changed_files=changed_files, is_ci=is_ci)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
