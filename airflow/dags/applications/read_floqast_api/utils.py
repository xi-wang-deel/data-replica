def config():
    checklists_delta_cols = {
        "id": "varchar",
        "templateid": "varchar",
        "description": "varchar",
        "entityid": "varchar",
        "signatures": "varchar",
        "period": "varchar",
        "tags": "varchar",
        "folder": "varchar",
    }

    reconciliations_delta_cols = {
        "_id": "varchar",
        "entity": "varchar",
        "folder": "varchar",
        "type": "varchar",
        "name": "varchar",
        "glbalance": "varchar",
        "gl": "varchar",
        "currency": "varchar",
        "period": "varchar",
        "accounts": "varchar",
        "signatures": "varchar",
        "tags": "varchar",
        "journalsource": "varchar",
        "templateid": "varchar",
        "updatedat": "varchar",
    }

    airflow_audit_cols = {
        "_audit_created_date": "timestamp_tz",
        "_audit_created_by": "varchar",
    }

    table_configs = [
        {
            "table_name": "floqast_checklists",
            "unique_keys": ["id"],
            "delta_table_cols": checklists_delta_cols,
            "main_table_cols": {**checklists_delta_cols, **airflow_audit_cols},
            "delta_merge_strategy": "truncate_and_insert",
        },
        {
            "table_name": "floqast_reconciliations",
            "unique_keys": ["_id"],
            "delta_table_cols": reconciliations_delta_cols,
            "main_table_cols": {**reconciliations_delta_cols, **airflow_audit_cols},
            "delta_merge_strategy": "truncate_and_insert",
        },
    ]

    return table_configs
