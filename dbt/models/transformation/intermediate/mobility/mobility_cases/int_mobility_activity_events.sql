-- int_mobility_activity_events

{{ 
  config(
    materialized = 'incremental',
    unique_key = 'activity_event_id',
    incremental_strategy='delete+insert',
    transient = false,
    schema = 'mobility',
    tags = ['hourly', 'mobility']
  ) 
}}

with activity_events as (
    select
        activity_event_id,
        process_id,
        external_profile_id,
        profile_id,
        type,
        resource,
        action,
        created_at,
        updated_at,
        details,
        message,
        note_type,
        status,
        agent_type,
        agent_full_name,
        prev_agent_full_name,
        friendly_name,
        details:kind::varchar as kind

    from {{ ref('stg_deel_mobility__activity_events') }}
    where
        process_id is not null
        and resource is not null

    {% if is_incremental() %}
        and created_at >= coalesce(dateadd(day, -14, (select max(created_at) from {{ this }})), '2025-01-01') -- refresh last 14 days to keep a safe margin for infrequent event types
    {% endif %}
),

final as (
    select
        activity_event_id,
        process_id,
        external_profile_id,
        profile_id,
        type,
        resource,
        action,
        created_at,
        updated_at,
        details,
        message,
        note_type,
        status,
        agent_type,
        agent_full_name,
        prev_agent_full_name,
        friendly_name,
        kind

    from activity_events
)

select * from final
