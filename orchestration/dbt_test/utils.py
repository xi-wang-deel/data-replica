def check_files(changed_files: list, process_files_fn: callable):
    """
    Check modified SQL files in specified dbt model directories for configuration issues.
    This function filters the changed files to include only relevant dbt model files
    and excludes deprecated directories. It then processes these files to identify
    any configuration issues.

    Args:
        changed_files (list): Modified files to check.
        process_files_fn (callable): Function to process the files.
    """
    file_paths = [
        "dbt/models/transformation/",
        "dbt/models/analytics/",
        "dbt/models/reporting/",
        "dbt/models/data_science/",
        "dbt/models/outbound_integrations/",
        "dbt/models/people_analytics/",
        "dbt/models/customer_analytics/",
    ]
    excluded_deprecated_patterns = [
        path for path in changed_files if
        (("/_deprecated/" in path) or ("/customer_analytics/" in path) or ("/slack_alerts/" in path))
    ]
    process_files_fn(changed_files, file_paths, excluded_deprecated_patterns)
