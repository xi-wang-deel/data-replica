-- stg_deel_mobility__activity_events

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as activity_event_id,

        -- IDs
        process_id,
        external_profile_id,
        profile_id,

        -- Strings
        type,
        resource,
        action,
        details:message::varchar as message,
        details:noteType::varchar as note_type,
        details:status::varchar as status,
        details:agentType::varchar as agent_type,
        details:agent:fullName::varchar as agent_full_name,
        details:prevAgent:fullName::varchar as prev_agent_full_name,
        details:friendlyName::varchar as friendly_name,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        created_at,

        -- Semi-structured data
        details

        -- Other

    from {{ source('deel_mobility', 'activity_events') }}
    where _fivetran_deleted = false
)

select *
from final
