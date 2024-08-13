import os
import sys
import json
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def check_group_test(changed_files: list, is_ci: bool):
    """
    Tests that
     - ALL models in `staging`, `intermediate`, and `marts` directory have a `group` assigned
    """
    missing_groups = []
    manifest_path = "dbt/target/manifest.json"
    manifest_model_group = {}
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

    for node in manifest["nodes"].values():
        group_key = node['config'].get('group')
        if group_key:
            model_group_key = f"group.snowflake.{group_key}"
            if model_group_key in manifest['groups']:
                model_group = manifest['groups'][model_group_key]['name']
                manifest_model_group[node["name"]] = model_group

    processed_files = []  # Add processed files to avoid duplicates in message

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

    if missing_groups:
        if is_ci:
            comment_on_pr(comment_body=message)
        sys.exit(1)
    else:
        log.info("Found group assignment on all necessary files.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        is_ci = os.environ.get("CI", "false").lower() == "true"
        check_group_test(changed_files=changed_files, is_ci=is_ci)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
