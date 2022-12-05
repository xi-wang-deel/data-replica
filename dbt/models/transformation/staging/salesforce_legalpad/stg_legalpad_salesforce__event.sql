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
        -- ids
        id as event_id,
        who_id,
        what_id,
        account_id,
        owner_id,
        created_by_id,
        booked_by_c,

        -- strings
        subject,
        type,
        location,
        description,
        event_subtype,
        no_show_cp_c,
        canceled_cp_c,
        email_check_c,
        confirmed_cp_c,
        queue_name_cp_c,
        rescheduled_cp_c,
        router_name_cp_c,
        meeting_type_cp_c,
        sms_response_cp_c,
        meeting_series_cp_c,
        additional_details_c,
        response_status_cp_c,
        petition_folder_url_c,
        booked_by_prospect_cp_c,
        designated_assignee_cp_c,

        -- numerics
        duration_in_minutes,

        -- booleans

        -- dates
        end_date,
        created_date,
        end_date_time,
        activity_date,
        start_date_time,
        system_modstamp,
        activity_date_time,
        reminder_date_time
    from {{ source('salesforce_legalpad', 'event') }}
    where is_deleted = false
    )

select *
from source