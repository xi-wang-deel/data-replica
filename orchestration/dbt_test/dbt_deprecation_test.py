import os
import sys
import json
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def check_deprecated_files(changed_files: list, is_ci: bool):
    """
    Validates files in the 'changed_files' list containing '/_deprecated'
    are located in the correct directories and that models with '/_deprecated'
    have 'enabled = false' in the dbt manifest. Files with 'enabled = true' are
    appended to the deprecated_models_enabled list.

    Parameters:
    - changed_files (list): A list of file paths that have been modified.
    - is_ci (bool): A flag indicating if the function is running in a CI environment.
    """

    allowed_directories = [
        "dbt/models/analytics/_deprecated/",
        "dbt/models/transformation/_deprecated/",
        "dbt/models/reporting/_deprecated/",
        "dbt/models/outbound_integrations/_deprecated/",
        "dbt/models/people_analytics/_deprecated/",
    ]

    target_directories = [
        "dbt/models/"
    ]

    models_wrong_directory = []
    deprecated_models_enabled = []
    processed_files = []  # Add processed files to avoid duplicates in message (only for group check)

    message = ""

    manifest_path = "dbt/target/manifest.json"

    with open(manifest_path, "r") as file:
        manifest = json.load(file)

    # get enabled model names
    enabled_models = {
        node['name']: node.get('enabled', True)
        for node in manifest.get('nodes', {}).values()
    }

    for file in changed_files:
        if "/_deprecated" in file and file.startswith(tuple(target_directories)):
            # append to models_wrong_directory when deprecated model is outside permitted directories
            if not any(file.startswith(allowed_dir) for allowed_dir in allowed_directories):
                models_wrong_directory.append(file)
                continue  # skip enabled check for files in wrong directories

            if file.endswith(".sql") or file.endswith(".md"):
                base_name = os.path.basename(file).replace(".sql", "")
            elif any(file.endswith(ext) for ext in ["yaml", "yml"]):
                base_name = os.path.splitext(os.path.basename(file))[0]

            # Skip if base_name has already been processed
            if base_name in processed_files:
                continue

            # append to deprecated_models_enabled when deprecated model is listed in enabled_models
            if base_name in enabled_models and enabled_models[base_name] is not False:
                deprecated_models_enabled.append(file)
                processed_files.append(base_name)

    if models_wrong_directory:
        models_wrong_directory.sort()
        wrong_dir_str = "\n    - ".join(models_wrong_directory)
        mwd_message = (
            "\n\nThe following files are in the wrong `_deprecated` directory;"
            f"\n```\n    - {wrong_dir_str}"
            "\n```"
        )
        log.error(mwd_message)
        message += mwd_message

    if deprecated_models_enabled:
        deprecated_models_enabled.sort()
        deprecated_models_enabled_str = "\n    - ".join(deprecated_models_enabled)
        dme_message = (
            "\n\nThe following deprecated models have `enabled` set to `True`;"
            f"\n```\n    - {deprecated_models_enabled_str}"
            "\n```"
        )
        log.error(dme_message)
        message += dme_message

        message += (
            "\n\nSee here for details about our "
            "[dbt Model Deprecation](https://github.com/letsdeel/data/blob/master/"
            "standards/analytics_engineering/documents/project_and_model_structure.md#dbt-model-deprecation) "
            "standards."
        )

    if models_wrong_directory or deprecated_models_enabled:
        if is_ci:
            comment_on_pr(comment_body=message)
        sys.exit(1)
    else:
        log.info("All models follow dbt deprecation standards.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        is_ci = os.environ.get("CI", "false").lower() == "true"
        check_deprecated_files(changed_files=changed_files, is_ci=is_ci)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
