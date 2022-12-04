--stg_legalpad_salesforce__event.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- IDs
        ID as event_id,
        WHO_ID,
        WHAT_ID,
        ACCOUNT_ID,
        OWNER_ID,
        CREATED_BY_ID,
        BOOKED_BY_C,

        -- Strings
        SUBJECT,
        TYPE,
        LOCATION,
        DESCRIPTION,
        EVENT_SUBTYPE,
        NO_SHOW_CP_C,
        CANCELED_CP_C,
        EMAIL_CHECK_C,
        CONFIRMED_CP_C,
        QUEUE_NAME_CP_C,
        RESCHEDULED_CP_C,
        ROUTER_NAME_CP_C,
        MEETING_TYPE_CP_C,
        SMS_RESPONSE_CP_C,
        MEETING_SERIES_CP_C,
        ADDITIONAL_DETAILS_C,
        RESPONSE_STATUS_CP_C,
        PETITION_FOLDER_URL_C,
        BOOKED_BY_PROSPECT_CP_C,
        DESIGNATED_ASSIGNEE_CP_C,

        -- Numerics
        DURATION_IN_MINUTES,

        -- Booleans

        -- Dates
        END_DATE,
        CREATED_DATE,
        END_DATE_TIME,
        ACTIVITY_DATE,
        START_DATE_TIME,
        SYSTEM_MODSTAMP,
        ACTIVITY_DATE_TIME,
        REMINDER_DATE_TIME
    from {{ source('salesforce_legalpad', 'event') }}
    where is_deleted = false
    )
select
    *
from
    source