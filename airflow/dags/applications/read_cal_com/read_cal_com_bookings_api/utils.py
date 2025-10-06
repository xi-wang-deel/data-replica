def config():
    bookings_delta_cols = {
        "id": "integer",
        "uid": "varchar",
        "title": "varchar",
        "description": "varchar",
        "hosts": "varchar",
        "status": "varchar",
        "cancellationReason": "varchar",
        "cancelledByEmail": "varchar",
        "rescheduledFromUid": "varchar",
        "start": "varchar",
        "end": "varchar",
        "duration": "varchar",
        "eventTypeId": "varchar",
        "eventType": "varchar",
        "meetingUrl": "varchar",
        "location": "varchar",
        "absentHost": "varchar",
        "createdAt": "varchar",
        "updatedAt": "varchar",
        "metadata": "varchar",
        "rating": "varchar",
        "attendees": "varchar",
        "guests": "varchar",
        "bookingFieldsResponses": "varchar",
    }

    airflow_audit_cols = {
        "_audit_created_date": "timestamp_tz",
        "_audit_created_by": "varchar",
    }

    table_configs = {
        "table_name": "cal_bookings_v2",
        "unique_keys": ["id"],
        "delta_table_cols": bookings_delta_cols,
        "main_table_cols": {**bookings_delta_cols, **airflow_audit_cols},
        "update_ts_col": "updatedAt",
        "delta_merge_strategy": "merge",
    }

    return table_configs
