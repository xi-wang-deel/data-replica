def config():
    issue_boards_delta_cols = {
        "id": "varchar",
        "expand": "varchar",
        "self": "varchar",
        "key": "varchar",
        "board_id": "varchar",
        "ingested_at": "timestamp_tz",
    }

    # service_desk_requests_delta_cols = {
    #     "_expands": "varchar",
    #     "issueid": "varchar",
    #     "issuekey": "varchar",
    #     "summary": "varchar",
    #     "requesttypeid": "varchar",
    #     "servicedeskid": "varchar",
    #     "createddate": "varchar",
    #     "reporter": "varchar",
    #     "requestFieldValues": "varchar",
    #     "currentStatus": "varchar",
    #     "_links": "varchar",
    #     "ingested_at": "timestamp_tz",
    # }

    group_members_delta_cols = {
        "self": "varchar",
        "accountid": "varchar",
        "emailaddress": "varchar",
        "avatarurls": "varchar",
        "displayname": "varchar",
        "active": "varchar",
        "timezone": "varchar",
        "accounttype": "varchar",
        "group_id": "varchar",
        "ingested_at": "timestamp_tz",
    }

    airflow_audit_cols = {
        "_audit_created_date": "timestamp_tz",
        "_audit_created_by": "varchar",
    }

    table_configs = [
        {
            "table_name": "jira_issue_boards",
            "unique_keys": ["id", "board_id"],
            "delta_table_cols": issue_boards_delta_cols,
            "main_table_cols": {**issue_boards_delta_cols, **airflow_audit_cols},
            "delta_merge_strategy": "insert",
            "update_ts_col": "ingested_at",
        },
        # {
        #     "table_name": "jira_service_desk_requests",
        #     "unique_keys": ["issueid"],
        #     "delta_table_cols": service_desk_requests_delta_cols,
        #     "main_table_cols": {**service_desk_requests_delta_cols, **airflow_audit_cols},
        #     "delta_merge_strategy": "insert",
        #     "update_ts_col": "ingested_at",
        # },
        {
            "table_name": "jira_group_members",
            "unique_keys": ["accountid", "group_id"],
            "delta_table_cols": group_members_delta_cols,
            "main_table_cols": {**group_members_delta_cols, **airflow_audit_cols},
            "delta_merge_strategy": "insert",
            "update_ts_col": "ingested_at",
        },
    ]

    return table_configs
