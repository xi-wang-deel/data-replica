def config():
    balances_history_delta_cols = {
        "id": "varchar",
        "source": "varchar",
        "amount": "varchar",
        "currency": "varchar",
        "balance": "varchar",
        "description": "varchar",
        "fee": "varchar",
        "posted_at": "varchar",
        "source_type": "varchar",
        "transaction_type": "varchar",
    }

    airflow_audit_cols = {
        "_audit_created_date": "timestamp_tz",
        "_audit_created_by": "varchar",
    }

    table_configs = [
        {
            "table_name": "airwallex_balances_history",
            "unique_keys": ["id"],
            "delta_table_cols": balances_history_delta_cols,
            "main_table_cols": {**balances_history_delta_cols, **airflow_audit_cols},
            "delta_merge_strategy": "merge",
        },
    ]

    return table_configs
