import os
import sys
import json
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr


def check_parent_child_nodes(changed_files: list):
    """
    Identifies and checks specific parent-child model relationships within the dbt manifest,
    focusing on cases where:

    - The parent model is tagged as 'hourly',
    - The child model is tagged as 'daily',
    - Both the parent and child models are included in the list of modified files (i.e., files ending with `.sql`).

    If such parent-child combinations are found, they are logged as an error, warning of potential
    scheduling conflicts between 'hourly' and 'daily' models. This indicates that the DAGs
    responsible for both models might need to be manually managed or rerun to avoid sequencing errors.
    If no such combinations are found, an informational message is logged indicating no issues.

    The function:
    - Loads the dbt manifest from the `manifest.json` file.
    - Filters the models to only include those that are both tagged and modified.
    - Checks each model's dependencies and cross-references parent-child relationships.
    - Identifies cases where an 'hourly' model depends on a 'daily' model, both of which are modified.

    Parameters:
    - changed_files (list): A list of modified file paths, used to filter the models
      that have been modified and should be checked for parent-child dependencies.
    """
    manifest_path = "dbt/target/manifest.json"

    try:
        with open(manifest_path, "r") as file:
            manifest = json.load(file)
    except FileNotFoundError:
        log.error(f"Manifest file not found at {manifest_path}")
        sys.exit(1)

    models = {}

    for node_name, node in manifest.get("nodes", {}).items():
        if node.get("resource_type") == "model":
            models[node_name] = node

    changed_model_names = []

    for file in changed_files:
        if file.endswith(".sql"):
            changed_model_names.append(os.path.basename(file).replace(".sql", ""))

    parent_child_combinations = []

    for node_name, node in models.items():
        if node["name"] in changed_model_names and "hourly" in node.get("tags", []):
            for child_name in node.get("depends_on", {}).get("nodes", []):
                if (
                    child_name in models
                    and models[child_name]["name"] in changed_model_names
                    and "daily" in models[child_name].get("tags", [])
                ):
                    parent_child_combinations.append(
                        (f"{node['name']} (hourly)", f"{models[child_name]['name']} (daily)")
                    )

    if parent_child_combinations:
        combinations_str = "\n    - ".join(f"{child} -> {parent}" for parent, child in parent_child_combinations)
        message = (
            "\n\n🚨 The following `daily` models and `hourly` downstream references were modified:"
            f"\n```\n    - {combinations_str}"
            "\n```"
            "\nPlease investigate and run the Adhoc DAG to avoid sequencing errors."
        )
        log.error(message)
        comment_on_pr(comment_body=message)
    else:
        log.info("No parent-child model combinations with specified tags found in the changed files.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        check_parent_child_nodes(changed_files=changed_files)
    else:
        log.error(
            "No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
