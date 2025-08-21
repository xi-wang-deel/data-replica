def table_configs():

    airflow_audit_cols = {
        "_audit_created_date": "TIMESTAMP_TZ",
        "_audit_created_by": "VARCHAR",
    }

    root_cause_records_delta_cols = {
        "url": "VARCHAR",
        "id": "VARCHAR",
        "name": "VARCHAR",
        "custom_object_key": "VARCHAR",
        "custom_object_fields": "VARCHAR",
        "created_by_user_id": "VARCHAR",
        "updated_by_user_id": "VARCHAR",
        "created_at": "TIMESTAMP_TZ",
        "updated_at": "TIMESTAMP_TZ",
        "external_id": "VARCHAR",
        "extracted_date": "DATE",
    }

    root_cause_profile_visibility_delta_cols = {
        "id": "VARCHAR",
        "url": "VARCHAR",
        "name": "VARCHAR",
        "custom_object_key": "VARCHAR",
        "custom_object_fields": "VARCHAR",
        "created_by_user_id": "VARCHAR",
        "updated_by_user_id": "VARCHAR",
        "created_at": "TIMESTAMP_TZ",
        "updated_at": "TIMESTAMP_TZ",
        "external_id": "VARCHAR",
        "photo": "VARCHAR",
        "extracted_date": "DATE",
    }

    root_cause_records_main_cols = {**root_cause_records_delta_cols, **airflow_audit_cols}
    root_cause_profile_visibility_main_cols = {**root_cause_profile_visibility_delta_cols, **airflow_audit_cols}

    table_configs = [
        {
            "table_name": "zd_support_root_cause_records",
            "delta_table_cols": root_cause_records_delta_cols,
            "main_table_cols": root_cause_records_main_cols,
            "delta_merge_strategy": "insert",
            "unique_keys": ["id", "extracted_date"],
        },
        {
            "table_name": "zd_support_root_cause_profile_visibility",
            "delta_table_cols": root_cause_profile_visibility_delta_cols,
            "main_table_cols": root_cause_profile_visibility_main_cols,
            "delta_merge_strategy": "merge",
            "unique_keys": ["id"],
            "update_ts_column": "updated_at",
        }
    ]

    return table_configs
