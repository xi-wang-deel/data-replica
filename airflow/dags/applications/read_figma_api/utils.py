def config():
    component_actions_by_component_delta_cols = {
        "component_key": "varchar",
        "week": "varchar",
        "detachments": "varchar",
        "insertions": "varchar",
        "component_name": "varchar",
        "component_set_key": "varchar",
        "component_set_name": "varchar",
        "file_date": "varchar",
    }

    component_actions_by_team_delta_cols = {
        "team_name": "varchar",
        "workspace_name": "varchar",
        "week": "varchar",
        "detachments": "varchar",
        "insertions": "varchar",
        "file_date": "varchar",
    }

    component_usage_by_component_delta_cols = {
        "component_key": "varchar",
        "component_name": "varchar",
        "usages": "varchar",
        "teams_using": "varchar",
        "files_using": "varchar",
        "file_date": "varchar",
    }

    component_usage_by_file_delta_cols = {
        "file_name": "varchar",
        "team_name": "varchar",
        "workspace_name": "varchar",
        "usages": "varchar",
        "file_date": "varchar",
    }

    airflow_audit_cols = {
        "_audit_created_date": "timestamp_tz",
        "_audit_created_by": "varchar",
    }

    table_configs = [
        {
            "table_name": "figma_component_actions_by_component",
            "unique_keys": ["component_key", "week"],
            "delta_table_cols": component_actions_by_component_delta_cols,
            "main_table_cols": {**component_actions_by_component_delta_cols, **airflow_audit_cols},
            "delta_merge_strategy": "merge",
        },
        {
            "table_name": "figma_component_actions_by_team",
            "unique_keys": ["team_name", "week"],
            "delta_table_cols": component_actions_by_team_delta_cols,
            "main_table_cols": {**component_actions_by_team_delta_cols, **airflow_audit_cols},
            "delta_merge_strategy": "merge",
        },
        {
            "table_name": "figma_component_usage_by_component",
            "unique_keys": ["component_key", "file_date"],
            "delta_table_cols": component_usage_by_component_delta_cols,
            "main_table_cols": {**component_usage_by_component_delta_cols, **airflow_audit_cols},
            "delta_merge_strategy": "merge",
        },
        {
            "table_name": "figma_component_usage_by_file",
            "unique_keys": ["file_name", "workspace_name", "team_name", "file_date"],
            "delta_table_cols": component_usage_by_file_delta_cols,
            "main_table_cols": {**component_usage_by_file_delta_cols, **airflow_audit_cols},
            "delta_merge_strategy": "merge",
        }
    ]

    return table_configs
