def config():

    cal_routing_forms_delta_cols = {
        "id": "varchar",
        "description": "varchar",
        "position": "varchar",
        "routes": "varchar",
        "createdAt": "varchar",
        "updatedAt": "varchar",
        "name": "varchar",
        "fields": "varchar",
        "updatedById": "varchar",
        "userId": "varchar",
        "teamId": "varchar",
        "disabled": "varchar",
        "settings": "varchar",
    }

    cal_routing_form_responses_delta_cols = {
        "id": "varchar",
        "formId": "varchar",
        "formFillerId": "varchar",
        "routedToBookingUid": "varchar",
        "response": "varchar",
        "createdAt": "varchar",
    }

    airflow_audit_cols = {
        "_audit_created_date": "timestamp_tz",
        "_audit_created_by": "varchar",
    }

    table_configs = [
        {
            "table_name": "cal_routing_forms",
            "unique_keys": ["id"],
            "delta_table_cols": cal_routing_forms_delta_cols,
            "main_table_cols": {**cal_routing_forms_delta_cols, **airflow_audit_cols},
            "merge_strategy": "merge",
        },
        {
            "table_name": "cal_routing_form_responses",
            "unique_keys": ["id"],
            "delta_table_cols": cal_routing_form_responses_delta_cols,
            "main_table_cols": {**cal_routing_form_responses_delta_cols, **airflow_audit_cols},
            "merge_strategy": "insert",
        },
    ]

    return table_configs
