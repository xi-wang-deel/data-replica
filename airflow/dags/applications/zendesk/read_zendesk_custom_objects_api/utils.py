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

    shared_delta_cols = {
        # These columns are common in all custom object records.
        # If an endpoint does not share these columns, a new delta_table_cols dict should be created.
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
    shared_main_cols = {**shared_delta_cols, **airflow_audit_cols}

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
            "delta_table_cols": shared_delta_cols,
            "main_table_cols": shared_main_cols,
            "delta_merge_strategy": "merge",
            "unique_keys": ["id"],
            "update_ts_column": "updated_at",
        },
        {
            "table_name": "zd_support_custom_objects_ai_level_0",
            "delta_table_cols": shared_delta_cols,
            "main_table_cols": shared_main_cols,
            "delta_merge_strategy": "merge",
            "unique_keys": ["id", "extracted_date"],
            "update_ts_column": "updated_at",
        },
        {
            "table_name": "zd_support_custom_objects_root_cause_domain",
            "delta_table_cols": shared_delta_cols,
            "main_table_cols": shared_main_cols,
            "delta_merge_strategy": "merge",
            "unique_keys": ["id", "extracted_date"],
            "update_ts_column": "updated_at",
        },
    ]

    return table_configs
