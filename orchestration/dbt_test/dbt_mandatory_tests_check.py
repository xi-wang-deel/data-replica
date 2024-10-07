import os
import sys
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr
import yaml


def check_mandatory_test(changed_files: list, is_ci: bool):
    """
    Tests that
     - ALL models in `transformation/staging` directory have a `unique` and `not_null` test
     - ALL models in `transformation/intermediate` and `analytics/marts` directories have a `unique` and
        `not_null` test, ONLY when they contain a JOIN clause
    """
    missing_yml = []
    missing_mandatory_tests = []
    required_test_paths = [
        "dbt/models/transformation/staging"
    ]
    conditional_test_paths = [
        "dbt/models/transformation/intermediate",
        "dbt/models/analytics/marts",
    ]
    yaml_files = ["yaml", "yml"]
    all_file_types = yaml_files + ["sql"]
    excluded_suffix_patterns = [
        "sources.yaml",
        "sources.yml",
    ]
    file_paths = required_test_paths + conditional_test_paths
    message = ""
    for file in changed_files:
        if (
            file.startswith(tuple(file_paths))
            and file.endswith(tuple(all_file_types))
            and not file.endswith(tuple(excluded_suffix_patterns))
        ):
            if file.endswith(".sql"):
                model_file = file
                base_name = os.path.basename(model_file).replace(".sql", "")
                dir_name = os.path.dirname(model_file)
                yml_file = os.path.join(dir_name, "_model_descriptions", f"{base_name}.yml")

            elif file.endswith(tuple(yaml_files)):
                yml_file = file
                file_dir = os.path.dirname(yml_file)
                file_name = os.path.splitext(os.path.basename(yml_file))[0]
                model_file = os.path.join(os.path.dirname(file_dir), file_name + ".sql")

            if model_file.startswith(tuple(conditional_test_paths)):
                if os.path.isfile(model_file):
                    try:
                        with open(model_file, "r") as sql_file:
                            sql_content = sql_file.read()
                    except Exception as e:
                        log.error(f"Error reading SQL file {model_file}: {e}")
                        continue  # Skip this file if there's an error reading it
                    if " join " not in sql_content.lower():
                        continue
                else:
                    continue  # Skip if SQL file does not exist

            if os.path.isfile(yml_file):
                try:
                    with open(yml_file, "r") as yml_file_:
                        model_config = yaml.safe_load(yml_file_)
                    if model_config is None:
                        continue  # Skip to the next file if the YAML file is empty or invalid
                except yaml.YAMLError:
                    continue  # Skip this file and continue processing

                has_tests = False
                for model in model_config.get('models', []):
                    for column in model.get('columns', []):
                        tests = column.get('data_tests', [])
                        # For instances where we add an 'where' clause, we treat as dict
                        unique_test = any(
                            test == "unique" or (isinstance(test, dict) and "unique" in test) for test in tests)
                        not_null_test = any(
                            test == "not_null" or (isinstance(test, dict) and "not_null" in test) for test in tests)
                        if unique_test and not_null_test:
                            has_tests = True
                            break

                if not has_tests:
                    missing_mandatory_tests.append(model_file)

    if missing_mandatory_tests:
        missing_mandatory_tests.sort()
        missing_mandatory_tests_str = "\n    - ".join(missing_mandatory_tests)
        mmt_message = (
            "\n\nEnsure that the models below have both not_null and unique tests on at least one column;"
            f"\n```\n    - {missing_mandatory_tests_str}"
            "\n```"
        )
        log.error(mmt_message)
        message += mmt_message

        message += (
            "\n\nFor more details on this check, see"
            "[announcement](https://letsdeel.slack.com/archives/C06UBNGSDJ4/p1722962371291029)."
        )

    if missing_yml or missing_mandatory_tests:
        if is_ci:
            comment_on_pr(comment_body=message)
        sys.exit(1)
    else:
        log.info("Found unique and not null tests on all files that need to have them.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        is_ci = os.environ.get("CI", "false").lower() == "true"
        check_mandatory_test(changed_files=changed_files, is_ci=is_ci)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
