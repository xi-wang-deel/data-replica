import os
import sys
import json
from orchestration.utils.logging_utils import log

MANIFEST_PATH = "dbt/target/manifest.json"


def nodes_metadata() -> dict:
    with open(MANIFEST_PATH, 'r') as f:
        manifest = json.load(f)
    nodes = manifest.get('nodes')
    return nodes


def models_missing_meta_tags_check(changed_files: list[str], nodes_metadata: dict) -> list[str]:
    for node_name, node_values in nodes_metadata.items():
        if node_values.get('original_file_path').lower() in changed_files:
            meta_owner = node_values.get('config', {}).get('meta', {}).get('owner', None)
            if meta_owner:
                changed_files.pop(changed_files.index(node_values.get('original_file_path').lower()))
    return changed_files


def output_errors(models_missing_meta_tags: list[str]) -> None:
    if models_missing_meta_tags:
        output_message = ("\n\nThe following models do not have an owner meta tag added in the `dbt_project.yml` "
                          "config file:\n```\n")
        for model in models_missing_meta_tags:
            output_message += f"- {model}: \n"
        output_message += ("``` \n"
                           "⚠ Make sure to build the models before running the `run_dbt_check` command.")
        log.error(output_message)
        sys.exit(1)
    else:
        log.info("All changed models have the required meta tags.")


if __name__ == '__main__':
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = ' '.join(sys.argv[1:])
    if changed_files_str:
        changed_files = changed_files_str.split(' ')
        sql_changed_files = [changed_file.replace('dbt/', '') for changed_file in changed_files if
                             changed_file.endswith('.sql')
                             and changed_file.startswith('dbt/models/')
                             and ('/_deprecated/' not in changed_file)]
        if sql_changed_files:
            nodes_metadata = nodes_metadata()
            models_missing_meta_tags = models_missing_meta_tags_check(changed_files=sql_changed_files,
                                                                      nodes_metadata=nodes_metadata)
            output_errors(models_missing_meta_tags=models_missing_meta_tags)

else:
    log.error(
        "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
    sys.exit(1)
