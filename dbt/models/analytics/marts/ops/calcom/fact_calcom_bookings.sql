-- fact_calcom_bookings

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['daily']
) }}

with deel_user_org_details as (
    select *
    from {{ ref('int_deel_hr_deel_org_chart') }}
),

final as (
    select

        -- IDs
        b.booking_id,
        b.booking_uid,

        b.event_id,
        b.calcom_user_id,
        b.zendesk_ticket_id,

        -- Strings
        b.title,
        b.additional_notes,
        b.status,
        b.detailed_status,
        b.cancellation_reason,
        b.cancellation_category,
        b.cancelled_by_email,
        b.cancelled_by_role,
        b.rescheduled_by_email,
        b.rescheduled_by_role,
        b.reschedule_reason,
        b.rescheduled_from_u_id,
        b.booking_host_email,
        b.booking_team_name,
        b.location,
        b.location_details,
        b.salesforce_opportunity_id,
        b.problem_statement,
        b.expected_outcome,
        b.meeting_day_type,
        b.booking_lead_time_category,
        {{ dbt_utils.generate_surrogate_key(['b.requestor_email_address']) }} as requestor_email_id,
        b.attendees_email_list,
        b.attendees_name_list,
        org.name as booking_host_name,
        org.department as host_department,
        org.manager_deel_work_email as host_direct_manager_email,
        org.manager_name as host_direct_manager_name,

        -- Numerics
        b.duration_in_seconds,
        b.booking_lead_time_days,
        b.booking_lead_time_minutes,
        b.meeting_hour,
        b.meeting_day_of_week,

        -- Booleans
        b.is_host_absent,
        b.is_attendee_absent,
        b.is_cancelled,
        b.is_rescheduled_booking,
        b.is_rescheduled,
        b.is_cancelled_by_host,
        b.is_cancelled_by_guest,
        b.is_rescheduled_by_host,
        b.is_rescheduled_by_guest,
        b.has_zendesk_ticket,
        b.has_salesforce_opportunity,
        b.has_cancellation_reason,
        b.is_same_day_booking,
        b.is_weekend_meeting,

        -- Dates
        b.booking_date,
        b.meeting_date,

        -- Timestamps
        b.created_at,
        b.started_at,
        b.ended_at

        -- Semi-structured data

    from {{ ref('int_calcom_bookings') }} as b
        left join deel_user_org_details as org
            on b.booking_host_email = org.deel_work_email
)

select *
from final
