def reports_config():

    fees_report_delta_cols = {
        "fee_category": "VARCHAR",
        "balance_transaction_created": "TIMESTAMP_NTZ",
        "balance_transaction_id": "VARCHAR",
        "balance_transaction_description": "VARCHAR",
        "incurred_by": "VARCHAR",
        "incurred_by_type": "VARCHAR",
        "amount": "NUMBER",
        "tax": "NUMBER",
        "currency": "VARCHAR",
        "incurred_at": "TIMESTAMP_NTZ",
        "product_feature_description": "VARCHAR"
    }

    balance_change_from_activity_delta_cols = {
        "balance_transaction_id": "varchar",
        "created_utc": "varchar",
        "available_on_utc": "varchar",
        "currency": "varchar",
        "gross": "varchar",
        "fee": "varchar",
        "net": "varchar",
        "reporting_category": "varchar",
        "source_id": "varchar",
        "description": "varchar",
        "customer_facing_amount": "varchar",
        "customer_facing_currency": "varchar",
        "automatic_payout_id": "varchar",
        "automatic_payout_effective_at": "varchar",
        "charge_id": "varchar",
        "payment_method_type": "varchar",
    }

    airflow_audit_cols = {
        "_audit_created_date": "timestamp_tz",
        "_audit_created_by": "varchar",
    }

    reports_config = [
        {
            "report_name": "stripe_fees.itemized.1",
            "delta_cols": fees_report_delta_cols,
            "main_cols": {**fees_report_delta_cols, **airflow_audit_cols},
            "unique_keys": ["balance_transaction_id", "incurred_by", "amount"],
            "has_custom_cols": False,
            "dedup_order_by": "incurred_at DESC",
        },
        {
            "report_name": "balance_change_from_activity.itemized.1",
            "delta_cols": balance_change_from_activity_delta_cols,
            "main_cols": {**balance_change_from_activity_delta_cols, **airflow_audit_cols},
            "unique_keys": ["balance_transaction_id"],
            "has_custom_cols": True,
            "dedup_order_by": "created_utc DESC",
        }
    ]

    return reports_config
