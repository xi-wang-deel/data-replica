-- stg_sentry__project_error_event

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
        group_id,
        id as project_error_event_id,

        -- Strings
        title as project_error_event_title,
        location as project_error_event_location,
        platform as project_error_event_platform,
        message as project_error_event_message,
        ip_address as project_error_event_ip_address,
        culprit as project_error_event_culprit,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        date_created as created_at,
        _fivetran_synced,

        -- Semi-structured data
        user_data as project_error_event_user_data

        -- Other

    from {{ source('sentry', 'project_error_event') }}
    where _fivetran_deleted = false
)

select *
from final
