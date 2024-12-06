import os
import sys
import json
from datetime import datetime
from croniter import croniter
from orchestration.utils.logging_utils import log
from orchestration.utils.snowflake_utils import execute_query
from orchestration.utils.github_utils import comment_on_pr


def get_dag_intervals():
    """
    Retrieves and calculates execution intervals (in seconds) for DAGs based on their cron schedules.

    Key Features:
    - Queries the database to fetch DAG tags, IDs, and schedule intervals.
    - Uses `croniter` to parse cron expressions and compute the time difference between consecutive runs.
    - Returns a dictionary where keys are DAG tags and values are the calculated intervals in seconds.
    - Logs errors for invalid cron expressions and assigns `None` to those DAGs.
    """
    dag_query = """
        select
            tag.value::varchar as tag,
            dag_id,
            schedule_interval
        from raw.data_observability.airflow_dags,
        lateral flatten(input => parse_json(dbt_tags)) as tag
        where
            dag_id in (
                'dbt_core_deel_databases',
                'dbt_jira',
                'dbt_core_customer_support_playvox',
                'dbt_gainsight',
                'dbt_core_midnight',
                'dbt_attribution_model',
                'dbt_legalpad_models',
                'dbt_deel_databases_quick_sync',
                'dbt_bi_daily',
                'dbt_core_customer_support'
            )
            and tag is not null
        ;
    """
    hardcoded_dags = execute_query(query=dag_query, returns_results=True)
    base_time = datetime.now()
    cron_intervals = {}
    for row in hardcoded_dags:
        tag = row.get('TAG')
        cron_expr = row.get('SCHEDULE_INTERVAL')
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
