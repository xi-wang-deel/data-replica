import os
import sys
import yaml
from collections import defaultdict
from orchestration.utils.logging_utils import log


def validate_group_key(yml_content, yml_file):
    """
    Checks if the 'group' configuration is missing in the YML content.
    Returns a message if missing; otherwise, returns True.
    """
    if "models" in yml_content:
        for model in yml_content["models"]:
            if "config" in model and "group" in model["config"]:
                group_value = model["config"]["group"]
                if not group_value:
                    return "Missing `group` key in model"
            else:
                return "The following files are missing `group` key in model"

    return True


def validate_models_key(yml_content, yml_file):
    """
    Checks if the 'models' configuration is missing in the YML content.
    Returns a message if missing; otherwise, returns True.
    """
    if "models" in yml_content:
        return True
    return "The following files are missing 'models' key"


def validate_model_count(yml_content, yml_file):
    """
    Checks if the YML content is defining a single `models` configuration.
    Returns a message if > 1; otherwise, returns True.
    """
    models = yml_content.get('models', [])
    model_count = len(models)
    if model_count > 1:
        return "The following files have multiple `models` defined, please limit this to one"
    return True


def validate_name_matches_filename(yml_content, yml_file):
    """
    Checks if the YML `name` defined aligns with the file name.
    Returns a message if misaligned; otherwise, returns True.
    """
    base_name = os.path.splitext(os.path.basename(yml_file))[0]
    if "models" not in yml_content:
        return True

    # If there are multiple models, skip reporting the error
    if len(yml_content["models"]) != 1:
        return True

    for model in yml_content["models"]:
        if "name" in model and model["name"] != base_name:
            return "The following files have an incorrect `name` argument"

    return True


def validate_data_tests(yml_content, yml_file):
    """
    Checks that files requiring testing, have both a unique and not_null test enabled.
    We validate that all staging files have a test enabled, and any models with a JOIN key.
    If required test is not present, or the SQL file does not exist, we omit a message.
    """
    base_name = os.path.splitext(os.path.basename(yml_file))[0]
    sql_file_path = os.path.join(os.path.dirname(yml_file).replace('_model_descriptions', ''), f"{base_name}.sql")
    if not os.path.exists(sql_file_path):
        return True

    try:
        with open(sql_file_path, 'r') as sql_file:
            sql_content = sql_file.read()
            join_present = 'JOIN' in sql_content or 'JOIN' in sql_content.upper()
    except FileNotFoundError:
        return True

    if "models" in yml_content:
        for model in yml_content["models"]:
            if model.get('name') == base_name:
                # Determine if data tests are required based on join_present or staging path
                requires_data_tests = join_present or 'staging' in os.path.dirname(yml_file)
                if requires_data_tests:
                    columns = model.get("columns", None)

                    # Return error if no columns are defined
                    if not columns:
                        return "The following files require at least one column " \
                               "with `data_tests` for `unique` and `not_null`"

                    # Check for the required tests ('unique' and 'not_null')
                    has_required_tests = any(
                        any(
                            test == "unique" or (isinstance(test, dict) and "unique" in test)
                            for test in column.get("data_tests", [])
                        ) and any(
                            test == "not_null" or (isinstance(test, dict) and "not_null" in test)
                            for test in column.get("data_tests", [])
                        )
                        for column in columns
                    )

                    # Return error if required tests are missing
                    if not has_required_tests:
                        return "The following files require at least one column " \
                               "with `data_tests` for 'unique' and `not_null`"

    return True


def run_tests_on_yaml(yml_file, tests):
    """
    Function dedicated to running the list of tests provided.
    This function will assist in logging all files that has issues with opening and parsing.
    """
    try:
        with open(yml_file, "r") as f:
            yml_content = yaml.safe_load(f)
            if yml_content is None:
                return ["The following files are empty or contains invalid YAML"]
    except yaml.YAMLError:
        return ["The following YML files has issues parsing"]
    except FileNotFoundError:
        return ""

    errors = []
    for test in tests:
        result = test(yml_content, yml_file)
        if result is not True:  # Test failed
            errors.append(result)

    return errors


def check_yml_file(changed_files: list):
    """
    Runs YAML validation tests for the given changed files.

    This function validates the modified dbt model files, ensuring they follow the expected structure.
    It filters the changed files to include only YAML and SQL files within specific model directories,
    excluding deprecated patterns and irrelevant suffixes. The function runs several tests to verify
    proper configurations in the dbt model YAML files, logs any errors, and exits with a failure status
    in case issues are found.

    Args:
        changed_files (list): List of changed files in the repository.
    """
    file_paths = [
        "dbt/models/transformation/staging",
        "dbt/models/transformation/intermediate",
        "dbt/models/analytics/marts",
    ]
    yaml_files = ["yaml", "yml"]
    all_file_types = yaml_files + ["sql"]
    exclude_path_patterns = ["/_deprecated/", "/dbt_artifacts/"]
    excluded__path_patterns = [
        path for path in changed_files
        if any(pattern in path for pattern in exclude_path_patterns)
    ]
    excluded_suffix_patterns = [
        "sources.yaml",
        "sources.yml",
    ]

    message = ""
    model_issues = defaultdict(list)
    processed_models = set()

    tests = [
        validate_group_key,
        validate_models_key,
        validate_name_matches_filename,
        validate_data_tests,
        validate_model_count,
    ]

    for file in changed_files:
        if (
            file.startswith(tuple(file_paths))
            and file.endswith(tuple(all_file_types))
            and not file.startswith(tuple(excluded__path_patterns))
            and not file.endswith(tuple(excluded_suffix_patterns))
        ):

            model_name = os.path.splitext(os.path.basename(file))[0]

            if model_name in processed_models:
                continue
            processed_models.add(model_name)

            # Process the corresponding SQL file (if it's a SQL file or a related YML file)
            if file.endswith(tuple(yaml_files)):
                yml_file_path = file

            elif file.endswith('.sql'):
                yml_file_path = file.replace('.sql', '.yml').replace(
                    f"/{model_name}.yml", f"/_model_descriptions/{model_name}.yml"
                )

            if yml_file_path.endswith(tuple(yaml_files)):
                errors = run_tests_on_yaml(yml_file_path, tests)
                if errors:
                    for error in errors:
                        model_issues[error].append(yml_file_path)

    if model_issues:
        issue_messages = []
        for issue, files in model_issues.items():
            issue_message = f"\n\n{issue}:\n```\n    - " + "\n    - ".join(files) + "\n```"
            issue_messages.append(issue_message)

        issue_output = "".join(issue_messages)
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
        check_yml_file(changed_files=changed_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument."
        )
        sys.exit(1)
