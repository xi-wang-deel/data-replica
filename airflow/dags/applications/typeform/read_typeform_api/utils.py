def configs():
    airflow_audit_cols = {
        "_audit_created_date": "TIMESTAMP_TZ",
        "_audit_created_by": "VARCHAR",
    }
    responses_delta_cols = {
        "LANDING_ID": "VARCHAR",
        "TOKEN": "VARCHAR",
        "RESPONSE_ID": "VARCHAR",
        "LANDED_AT": "VARCHAR",
        "SUBMITTED_AT": "VARCHAR",
        "METADATA_USER_AGENT": "VARCHAR",
        "METADATA_PLATFORM": "VARCHAR",
        "METADATA_REFERER": "VARCHAR",
        "METADATA_NETWORK_ID": "VARCHAR",
        "METADATA_BROWSER": "VARCHAR",
        "HIDDEN_ADHOC": "VARCHAR",
        "HIDDEN_CSM_EMAIL": "VARCHAR",
        "HIDDEN_ORG_ID": "VARCHAR",
        "HIDDEN_USER_EMAIL": "VARCHAR",
        "HIDDEN_USER_ID": "VARCHAR",
        "CALCULATED_SCORE": "VARCHAR",
        "ANSWERS": "VARCHAR",
        "ENDPOINT": "VARCHAR",
        "HIDDEN_EMAIL": "VARCHAR",
        "HIDDEN_OBM_EMAIL": "VARCHAR",
        "TYPE": "VARCHAR",
        "VALUE": "VARCHAR",
        "FIELD_TYPE": "VARCHAR",
        "FIELD_ID": "VARCHAR",
        "FIELD_REF": "VARCHAR",
        "HIDDEN_PIM_EMAIL": "VARCHAR",
        "RESPONSE_TYPE": "VARCHAR",
        "HIDDEN_ENTITY_ID": "VARCHAR",
        "HIDDEN_ADMIN_LINK": "VARCHAR",
        "HIDDEN_ORG_NAME": "VARCHAR",
        "HIDDEN_ORG_AGE": "VARCHAR",
    }

    questions_delta_cols = {
        "SETTINGS": "VARCHAR",
        "TITLE": "VARCHAR",
        "FIELDS": "VARCHAR",
        "LAST_UPDATED_AT": "VARCHAR",
        "THEME": "VARCHAR",
        "TYPE": "VARCHAR",
        "WELCOME_SCREENS": "VARCHAR",
        "PUBLISHED_AT": "VARCHAR",
        "THANKYOU_SCREENS": "VARCHAR",
        "ID": "VARCHAR",
        "CREATED_AT": "VARCHAR",
        "_LINKS": "VARCHAR",
        "WORKSPACE": "VARCHAR",
        "HIDDEN": "VARCHAR",
        "LOGIC": "VARCHAR",
    }

    table_configs = [
        {
            "table_name": "typeform_api_data",
            "unique_keys": ["RESPONSE_ID", "FIELD_ID"],
            "delta_table_cols": responses_delta_cols,
            "main_table_cols": {**responses_delta_cols, **airflow_audit_cols},
        },
        {
            "table_name": "typeform_questions",
            "unique_keys": ["ID"],
            "delta_table_cols": questions_delta_cols,
            "main_table_cols": {**questions_delta_cols, **airflow_audit_cols},
        },
    ]

    return table_configs
