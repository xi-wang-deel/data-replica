-- stg_sentry__issue_event

{{
  config(
    materialized = 'view',
    schema = 'sentry',
    tags = ['daily'],
    enabled = false
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        project_id,
        id as issue_event_id,
        group_id,

        -- Strings
        location as issue_event_location,
        title as issue_event_title,
        culprit as issue_event_culprit,
        platform as issue_event_platform,
        ip_address as issue_event_ip_address,
        message as issue_event_message,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        date_created as created_at,

        -- Semi-structured data
        user_data as issue_event_user_data

        -- Other

    from {{ source('sentry', 'issue_event') }}
    where _fivetran_deleted = false
)

select *
from final
