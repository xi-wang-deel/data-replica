-- stg_deel_ats__scheduled_interviews

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as scheduled_interview_id,
        -- IDs
        application_activity_id,
        calcom_booking_id,
        organization_id,
        calcom_event_id,

        -- Strings
        meeting_url,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        created_at,
        ends_at,
        updated_at,
        starts_at

    from {{ source('deel_ats_stream', 'scheduled_interviews') }}
    where "_meta/op" != 'd'
)

select *
from final
