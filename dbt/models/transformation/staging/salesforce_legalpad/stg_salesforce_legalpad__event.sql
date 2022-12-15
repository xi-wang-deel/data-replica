--stg_salesforce_legalpad__event.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        -- ids
        id as event_id,
        who_id,
        case
            when who_id like '003%'
                then who_id
            else null
        end as contact_id,
        case
            when who_id like '00Q%'
                then who_id
            else null
        end as lead_id,
        what_id,
        account_id,
        owner_id,
        created_by_id,
        booked_by_c as booked_by,

        -- strings
        subject,
        type,
        location,
        description,
        event_subtype,
        no_show_cp_c as cp_no_show,
        canceled_cp_c as cp_canceled,
        email_check_c as email_check,
        confirmed_cp_c as cp_confirmed,
        queue_name_cp_c as cp_queue_name,
        rescheduled_cp_c as cp_rescheduled,
        router_name_cp_c as cp_router_name,
        meeting_type_cp_c as cp_meeting_type,
        sms_response_cp_c as cp_sms_response,
        meeting_series_cp_c as cp_meeting_series,
        additional_details_c as additional_details,
        response_status_cp_c as cp_response_status,
        petition_folder_url_c petition_folder_url,
        booked_by_prospect_cp_c as cp_booked_by_prospect,
        designated_assignee_cp_c as cp_designated_assignee,
        case
            when no_show_cp_c = 'TRUE'
                then 'No Show'
            when canceled_cp_c = 'TRUE'
                then 'Cancelled'
            else 'Occurred'
        end as call_outcome,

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
