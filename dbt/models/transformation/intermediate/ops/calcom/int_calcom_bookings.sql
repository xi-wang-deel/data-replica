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

        -- Numerics
        timestampdiff(second, b.started_at, b.ended_at) as duration_in_seconds,

        -- Booleans

        -- Dates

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
