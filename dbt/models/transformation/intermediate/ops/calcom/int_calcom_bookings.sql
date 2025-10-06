-- int_calcom_bookings

{{
  config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
  )
}}

with bookings as (
    select *
    from {{ ref('stg_api_calcom_deel__bookings_v2') }}
),

responses as ( --Aggregates in a list all the booking attendees
    select
        b.booking_id,
        array_to_string(
            array_compact(array_agg(case when r.value:email::string != '' then lower(r.value:email::string) end)),
            ', '
        ) as attendees_email_list,
        array_to_string(
            array_compact(array_agg(case when r.value:name::string != '' then lower(r.value:name::string) end)),
            ', '
        ) as attendees_name_list
    from bookings as b,
        lateral flatten(b.attendees) as r
    group by 1
),

final as (
    select
        -- IDs
        b.booking_id,
        b.booking_uid,
        b.event_id,
        b.calcom_user_id,
        try_to_number(split_part(b.title, '- #', 2)) as zendesk_ticket_id,

        -- Strings
        b.title,
        b.additional_notes,
        b.status,
        case
            when b.status = 'cancelled' and b.rescheduled_by_email is not null then 'rescheduled'
            else b.status
        end as detailed_status,
        b.cancellation_reason,
        b.cancelled_by_email,
        b.rescheduled_by_email,
        b.reschedule_reason,
        b.rescheduled_from_u_id,
        b.booking_host_email,
        b.booking_host_name,
        b.booking_team_name,
        case
            when b.location = 'integrations:google:meet' then 'Google Meet'
            when b.location = 'integrations:daily' then 'Cal Video'
            when b.location = 'link' then 'Link'
            when b.location = 'integrations:zoom' then 'Zoom'
            when b.location = 'phone' then 'Phone'
            when b.location = 'conferencing' then 'Conferencing'
            when b.location = '""' then null
        end as location,
        b.location_details,
        b.salesforce_opportunity_id,
        b.problem_statement,
        b.expected_outcome,
        b.responses:email::string as requestor_email_address,
        b.responses:guests as guests_email_list,
        r.attendees_email_list,
        r.attendees_name_list,
        case
            when b.cancellation_reason ilike '%spam%' then 'Spam'
            when b.cancellation_reason ilike '%test%' then 'Test/Internal'
            when b.cancellation_reason ilike '%reschedul%' then 'Rescheduling'
            when b.cancellation_reason ilike '%solved%' then 'Issue Resolved'
            when b.cancellation_reason ilike any ('%mistake%', '%error%') then 'Booking Error'
            when b.cancellation_reason ilike any ('%conflict%', '%clash%', '%overlapping%') then 'Scheduling Conflict'
            when b.cancellation_reason ilike any ('%sick%', '%not feeling well%', '%personal%', '%family%', '%health%') then 'Health/Personal'
            when
                b.cancellation_reason ilike any ('%travel%', '%out of office%', '%ooo%', '%unavailable%', '%not available%')
                then 'Travel/Unavailable'
            when
                b.cancellation_reason ilike any ('%client cancel%', '%prospect%', '%declined%', '%not a fit%', '%wrong fit%')
                then 'Client/Prospect Issue'
            when b.cancellation_reason ilike any ('%time zone%', '%timezone%', '%technical%', '%it issues%') then 'Timezone/Technical'
            when b.cancellation_reason ilike any ('%duplicate%', '%by accident%', '%wrong%') then 'Duplicate/Wrong Booking'
            when b.cancellation_reason is not null and trim(b.cancellation_reason) != '' then 'Other Reason'
        end as cancellation_category,
        case
            when b.cancelled_by_email = b.booking_host_email then 'Host'
            when b.cancelled_by_email is not null and b.cancelled_by_email != b.booking_host_email then 'Guest'
            when b.status = 'cancelled' and b.rescheduled_by_email is null and b.cancelled_by_email is null then 'Unknown'
        end as cancelled_by_role,
        case
            when b.rescheduled_by_email = b.booking_host_email then 'Host'
            when b.rescheduled_by_email is not null and b.rescheduled_by_email != b.booking_host_email then 'Guest'
        end as rescheduled_by_role,
        case
            when datediff(day, b.created_at, b.started_at) = 0 then 'Same Day'
            when datediff(day, b.created_at, b.started_at) = 1 then '1 Day'
            when datediff(day, b.created_at, b.started_at) between 2 and 7 then '2-7 Days'
            when datediff(day, b.created_at, b.started_at) between 8 and 14 then '1-2 Weeks'
            when datediff(day, b.created_at, b.started_at) > 14 then '2+ Weeks'
            else 'Invalid'
        end as booking_lead_time_category,
        case
            when extract(dow from b.started_at) in (0, 6) then 'Weekend'
            else 'Weekday'
        end as meeting_day_type,

        -- Numerics
        timestampdiff(second, b.started_at, b.ended_at) as duration_in_seconds,
        datediff(day, b.created_at, b.started_at) as booking_lead_time_days,
        datediff(minute, b.created_at, b.started_at) as booking_lead_time_minutes,
        extract(hour from b.started_at) as meeting_hour,
        extract(dow from b.started_at) as meeting_day_of_week,

        -- Booleans
        b.is_host_absent,
        b.is_attendee_absent,
        iff(b.status = 'cancelled' and b.rescheduled_by_email is null, true, false) as is_cancelled,
        iff(b.rescheduled_from_u_id is not null, true, false) as is_rescheduled_booking,
        iff(b.rescheduled_by_email is not null, true, false) as is_rescheduled,
        iff(b.cancelled_by_email = b.booking_host_email, true, false) as is_cancelled_by_host,
        iff(b.cancelled_by_email is not null and b.cancelled_by_email != b.booking_host_email, true, false) as is_cancelled_by_guest,
        iff(b.rescheduled_by_email = b.booking_host_email, true, false) as is_rescheduled_by_host,
        iff(b.rescheduled_by_email is not null and b.rescheduled_by_email != b.booking_host_email, true, false) as is_rescheduled_by_guest,
        iff(zendesk_ticket_id is not null, true, false) as has_zendesk_ticket,
        iff(b.salesforce_opportunity_id is not null, true, false) as has_salesforce_opportunity,
        iff(b.cancellation_reason is not null and trim(b.cancellation_reason) != '', true, false) as has_cancellation_reason,
        iff(datediff(day, b.created_at, b.started_at) = 0, true, false) as is_same_day_booking,
        iff(extract(dow from b.started_at) in (0, 6), true, false) as is_weekend_meeting,


        -- Dates
        date(b.created_at) as booking_date,
        date(b.started_at) as meeting_date,

        -- Timestamps
        b.created_at,
        b.started_at,
        b.ended_at

        -- Semi-structured data

    from bookings as b
        left join responses as r
            on b.booking_id = r.booking_id
)

select *
from final
