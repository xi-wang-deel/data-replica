-- fact_legal_entity_calendar_events.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['daily']
) }}

with final as (

    select
        legal_entity_event_id,
        legal_entity_id,

        event_type,
        event_status,
        event_icon,
        event_title,
        event_description,
        responsibility,

        event_start_date,
        event_end_date,
        event_created_at,
        event_updated_at

    from {{ ref('stg_deel_public__legal_entity_key_events') }}
    where event_type = 'compliance'  -- include only compliance calendar events

)

select *
from final
