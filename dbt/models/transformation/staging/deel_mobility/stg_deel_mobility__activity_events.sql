-- stg_deel_mobility__activity_events

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
  )
}}

with source as (
    select
        * exclude (details),
        parse_json(details) as details
    from {{ source('deel_mobility_stream', 'activity_events') }}
    where "_meta/op" != 'd'
),

final as (
    select
        -- Primary Key
        id as activity_event_id,

        -- IDs
        process_id,
        external_profile_id,
        null::varchar as profile_id,

        -- Strings
        null::varchar as type,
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
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_ntz as updated_at,
        created_at::timestamp_ntz as created_at,

        -- Semi-structured data
        parse_json(details) as details

        -- Other

    from source
)

select *
from final
