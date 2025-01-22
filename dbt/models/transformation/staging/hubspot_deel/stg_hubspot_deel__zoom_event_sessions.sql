-- stg_hubspot_deel__zoom_event_sessions

{{
  config(
    materialized = 'view',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as zoom_session_id,

        -- Strings
        lower(property_session_name) as zoom_session_name,
        lower(property_session_type) as zoom_session_type,

        -- Numerics
        property_session_duration as zoom_session_duration,
        property_attend_duration as contact_attendance_duration,

        -- Timestamps
        created_at as zoom_session_created_at,
        property_join_time as contact_joined_zoom_session_at,
        property_leave_time as contact_left_zoom_session_at

    from {{ source('hubspot_deel', 'ze_session') }}
    )

select *
from final
