def configs():

    cal_group_event_types_delta_cols = {
            "event_id": "integer",
            "event_title": "varchar",
            "event_description": "varchar",
            "event_slug": "varchar",
            "event_length": "varchar",
            "membership_role": "varchar",
            "event_types": "varchar",
            "booker_url": "varchar",
            "profile": "varchar",
            "team_id": "varchar",
            "parent_id": "varchar",
            "metadata": "varchar",
            "extracted_date": "timestamp_tz",
        }

    cal_slots_delta_cols = {
            "date": "date",
            "time": "varchar",
            "event_id": "integer",
            "extracted_date": "timestamp_tz",
        }

    cal_user_event_types_delta_cols = {
        "event_id": "integer",
        "event_title": "varchar",
        "event_owner_id": "integer",
        "event_description": "varchar",
        "event_slug": "varchar",
        "event_length": "varchar",
        "minimum_booking_notice": "varchar",
        "is_instant_event": "varchar",
        "extracted_date": "timestamp_tz",
    }
    users_delta_cols = {
        "id": "integer",
        "username": "varchar",
        "name": "varchar",
        "email": "varchar",
        "emailVerified": "varchar",
        "bio": "varchar",
        "avatarUrl": "varchar",
        "timeZone": "varchar",
        "weekStart": "varchar",
        "appTheme": "varchar",
        "theme": "varchar",
        "defaultScheduleId": "varchar",
        "locale": "varchar",
        "timeFormat": "varchar",
        "hideBranding": "varchar",
        "brandColor": "varchar",
        "darkBrandColor": "varchar",
        "allowDynamicBooking": "varchar",
        "createdDate": "varchar",
        "verified": "varchar",
        "invitedTo": "varchar",
    }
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

    table_configs = [
        {
            "table_name": "cal_group_event_types",
            "unique_keys": ["extracted_date"],
            "delta_table_cols": cal_group_event_types_delta_cols,
            "main_table_cols": {**cal_group_event_types_delta_cols, **airflow_audit_cols},
        },
        {
            "table_name": "cal_slots",
            "unique_keys": ["extracted_date"],
            "delta_table_cols": cal_slots_delta_cols,
            "main_table_cols": {**cal_slots_delta_cols, **airflow_audit_cols},
        },
        {
            "table_name": "cal_user_event_types",
            "unique_keys": ["extracted_date"],
            "delta_table_cols": cal_user_event_types_delta_cols,
            "main_table_cols": {**cal_user_event_types_delta_cols, **airflow_audit_cols},
        },
        {
            "table_name": "cal_users",
            "unique_keys": ["id"],
            "delta_table_cols": users_delta_cols,
            "main_table_cols": {**users_delta_cols, **airflow_audit_cols},
        },
        {
            "table_name": "cal_bookings_v2",
            "unique_keys": ["id"],
            "delta_table_cols": bookings_delta_cols,
            "main_table_cols": {**bookings_delta_cols, **airflow_audit_cols},
        },
    ]

    return table_configs
