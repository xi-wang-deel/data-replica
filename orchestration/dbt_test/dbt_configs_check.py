import os
import sys
import json
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def check_config_test(changed_files: list, is_ci: bool):
    """
    Validates configuration for models within the changed models (CI or local) based on the following criteria:

    1. Group Assignment:
       - Ensures that all models located in the `staging`, `intermediate`, and `marts` directories
       have a `group` assigned in their configuration.
       - If any model within these directories is missing a `group` assignment, it logs an error
       and reports the missing configuration.

    2. Incremental Models Configuration:
       - Identifies all models with incremental materialization.
       - Among these incremental models, it checks for the `transient` configuration.
       - If an incremental model lacks a `transient = false` configuration, it logs an error and
       reports the missing configuration.

    Parameters:
    - changed_files (list): A list of file paths that have been modified, typically provided by the CI system.
    - is_ci (bool): A flag indicating if the function is running in a continuous integration (CI) environment.
    """
    manifest_path = "dbt/target/manifest.json"
    file_paths = [
        "dbt/models/transformation/staging",
        "dbt/models/transformation/intermediate",
        "dbt/models/analytics/marts",
    ]
    yaml_files = ["yaml", "yml"]
    all_file_types = yaml_files + ["sql"]
    excluded_prefix_patterns = [
        "dbt/models/analytics/_deprecated/",
        "dbt/models/transformation/_deprecated/",
    ]
    excluded_suffix_patterns = [
        "sources.yaml",
        "sources.yml",
    ]
    message = ""

    with open(manifest_path, "r") as file:
        manifest = json.load(file)

    manifest_model_group = {}
    incremental_models = []
    incremental_models_configured = []

    for node in manifest["nodes"].values():
        # Check and store models with groups
        group_key = node['config'].get('group')
        if group_key:
            model_group_key = f"group.snowflake.{group_key}"
            if model_group_key in manifest['groups']:
                model_group = manifest['groups'][model_group_key]['name']
                manifest_model_group[node["name"]] = model_group

        # Check and store models with incremental materialization
        materialization = node['config'].get('materialized')
        if materialization == 'incremental':
            incremental_models.append(node["name"])  # add to the list of incremental models
            transient = node['config'].get('transient', 'not set')
            if transient is False:
                incremental_models_configured.append(
                    node["name"])  # add to the list of non-transient incremental models (consider these "configured")

    missing_groups = []
    processed_files = []  # Add processed files to avoid duplicates in message (only for group check)

    missing_transient_config = []

    # for specified model paths, check for group config
    for file in changed_files:
        if (
            file.startswith(tuple(file_paths))
            and file.endswith(tuple(all_file_types))
            and not file.startswith(tuple(excluded_prefix_patterns))
            and not file.endswith(tuple(excluded_suffix_patterns))
        ):
            if file.endswith(".sql"):
                model_file = file
                base_name = os.path.basename(model_file).replace(".sql", "")

            elif file.endswith(tuple(yaml_files)):
                yml_file = file
                file_dir = os.path.dirname(yml_file)
                base_name = os.path.splitext(os.path.basename(yml_file))[0]
                model_file = os.path.join(os.path.dirname(file_dir), base_name + ".sql")

            # Skip if base_name has already been processed
            if base_name in processed_files:
                continue

            # Check if the base_name exists in the manifest_model_group
            if base_name not in manifest_model_group:
                missing_groups.append(model_file)
                processed_files.append(base_name)

        # applied to al file paths, check if changed model is incremental and missing transient flag
        if file.endswith(".sql"):
            model_file = file
            base_name = os.path.basename(model_file).replace(".sql", "")

            if base_name in incremental_models and base_name not in incremental_models_configured:
                missing_transient_config.append(model_file)

    if missing_groups:
        missing_groups.sort()
        missing_groups_str = "\n    - ".join(missing_groups)
        mmt_message = (
            "\n\nThe following files are missing 'group' assignment;"
            f"\n```\n    - {missing_groups_str}"
            "\n```"
        )
        log.error(mmt_message)
        message += mmt_message

    if missing_transient_config:
        missing_transient_config.sort()
        missing_transient_config_str = "\n    - ".join(missing_transient_config)
        my_message = (
            "\n\nBased on the modifications, we need a `transient = false` configuration on the following files;"
            f"\n```\n    - {missing_transient_config_str}"
            "\n```"
        )
        log.error(my_message)
        message += my_message

    if missing_groups or missing_transient_config:
        if is_ci:
            comment_on_pr(comment_body=message)
        sys.exit(1)
    else:
        log.info("No dbt configuration issues found.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        is_ci = os.environ.get("CI", "false").lower() == "true"
        check_config_test(changed_files=changed_files, is_ci=is_ci)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
