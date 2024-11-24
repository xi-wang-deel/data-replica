import os
import sys
import json
from datetime import datetime
from croniter import croniter
from orchestration.utils.logging_utils import log
from orchestration.utils.github_utils import comment_on_pr

# Hardcoded data for DAGs (currently utilizing the most frequently used DAGs)
# todo: investigate DAG ingestion and switch to dynamic data extraction from raw.data_observability.airflow_dags
hardcoded_dags = [
    {"tag": "hourly", "dag_id": "dbt_core_deel_databases", "schedule_interval": "0 */2 * * 1-5"},
    {"tag": "jira", "dag_id": "dbt_jira", "schedule_interval": "0 */1 * * *"},
    {"tag": "playvox", "dag_id": "dbt_core_customer_support_playvox", "schedule_interval": "@hourly"},
    {"tag": "gainsight", "dag_id": "dbt_gainsight", "schedule_interval": "0 * * * *"},
    {"tag": "daily", "dag_id": "dbt_core_midnight", "schedule_interval": "0 3 * * *"},
    {"tag": "salesforce", "dag_id": "dbt_attribution_model", "schedule_interval": "0 4-20/12 * * *"},
    {"tag": "legalpad", "dag_id": "dbt_legalpad_models", "schedule_interval": "0 */4 * * *"},
    {"tag": "quicksync", "dag_id": "dbt_deel_databases_quick_sync", "schedule_interval": "*/30 * * * *"},
    {"tag": "bi_daily", "dag_id": "dbt_bi_daily", "schedule_interval": "0 */12 * * *"},
    {"tag": "zendesk_support", "dag_id": "dbt_core_customer_support", "schedule_interval": "*/30 * * * *"},
]


def get_dag_intervals():
    """
    The `get_dag_intervals` function calculates the execution intervals (in seconds) for a set of DAGs
    based on their cron schedule expressions.

    Key functionality:
    - Uses the `croniter` library to parse the `schedule_interval` for each DAG.
    - Calculates the time between two consecutive runs to determine the interval.
    - Stores the results in a dictionary with DAG tags as keys and interval times (in seconds) as values.
    - Handles invalid cron expressions by logging an error and setting the interval to `None`.

    This function is designed to provide an accurate mapping of DAG tags to their execution intervals
    for monitoring or validation purposes.
    """
    base_time = datetime.now()
    cron_intervals = {}
    for row in hardcoded_dags:
        tag = row.get('tag')
        cron_expr = row.get('schedule_interval')
        try:
            cron = croniter(cron_expr, base_time)
            # Calculate two consecutive runs to determine the interval
            next_run = cron.get_next(datetime)
            next_next_run = cron.get_next(datetime)
            interval_seconds = (next_next_run - next_run).total_seconds()
            cron_intervals[tag] = interval_seconds
        except Exception as e:
            log.error(f"Invalid cron expression for tag '{tag}': {e}")
            cron_intervals[tag] = None
    return cron_intervals


def check_parent_child_nodes(changed_files: list):
    """
    The `check_parent_child_nodes` function validates the refresh intervals between parent and child nodes in
    a dbt project, ensuring that parent nodes do not refresh more slowly than their dependent child nodes.

    Key functionality:
    - Reads the dbt `manifest.json` file to extract models and snapshots.
    - Filters models and snapshots based on a provided list of changed files.
    - Uses the `get_dag_intervals` function to determine the refresh intervals for tags associated with each node.
    - Iterates through parent-child relationships (as defined in the `depends_on` section) to compare their
    refresh intervals.
    - Flags any parent-child relationships where the parent's refresh interval is slower than the child's and
    logs these issues in a structured format.

    Additional considerations:
    - Handles scenarios where no `manifest.json` is found by logging an informational message and returning early.
    - Skips interval comparisons if either the parent or child interval is `None`.
    - Logs and optionally exits with an error if sequencing issues are detected.
    - Provides an optional mechanism to comment on GitHub PRs with detected issues.
    """
    manifest_path = "dbt/target/manifest.json"

    if not os.path.exists(manifest_path):
        log.info("No manifest file present.")
        return

    with open(manifest_path, "r") as file:
        manifest = json.load(file)

    models = {}
    for node_name, node in manifest.get("nodes", {}).items():
        if node.get("resource_type") in ("model", "snapshot"):
            models[node_name] = node

    changed_model_names = [
        os.path.basename(file).replace(".sql", "") for file in changed_files if file.endswith(".sql")
    ]

    tag_intervals = get_dag_intervals()
    parent_child_issues = []

    # Collect parent-child relationships in advance to reduce nesting
    for node_name, node in models.items():
        if node["name"] not in changed_model_names:
            continue

        child_tags = node.get("tags", [])
        parent_names = node.get("depends_on", {}).get("nodes", [])
        # Check each parent node
        for parent_name in parent_names:
            if not any(keyword in parent_name for keyword in ["model", "snapshot"]):
                continue
            # extract parent name, removing resource type
            clean_parent_name = parent_name.split('.')[2] if len(parent_name.split('.')) >= 3 else parent_name
            if clean_parent_name not in changed_model_names:
                continue

            # Get the tags for the parent node
            parent_tags = models[parent_name].get("tags", [])

            # Compare parent and child tags for interval issues
            for parent_tag in parent_tags:
                parent_interval = tag_intervals.get(parent_tag)
                if parent_interval is None:
                    continue

                for child_tag in child_tags:
                    child_interval = tag_intervals.get(child_tag)
                    if child_interval and parent_interval > child_interval:
                        parent_child_issues.append(
                            f"{models[parent_name]['name']} ({parent_tag}) -> {node['name']} ({child_tag})"
                        )

    if parent_child_issues:
        issues_str = "\n    - ".join(parent_child_issues)
        message = (
            "\n\n🚨 The following parent-child relationships have slower parent refresh intervals than their children:"
            f"\n```\n    - {issues_str}"
            "\n```"
            "\nPlease investigate for sequencing issues, and run the Adhoc DAG after a successful push action."
        )
        log.error(message)
        comment_on_pr(comment_body=message)
    else:
        log.info("No sequencing issues detected.")


if __name__ == "__main__":
    changed_files_str = os.environ.get("CHANGED_FILES")
    if changed_files_str is None and len(sys.argv) > 1:
        changed_files_str = sys.argv[1]

    if changed_files_str:
        changed_files = changed_files_str.split()
        check_parent_child_nodes(changed_files=changed_files)
    else:
        log.error("No changed files provided. Please set CHANGED_FILES env var or pass as command-line argument.")
        sys.exit(1)
