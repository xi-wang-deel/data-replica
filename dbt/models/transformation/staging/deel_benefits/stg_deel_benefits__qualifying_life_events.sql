-- stg_deel_benefits__qualifying_life_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (
    select
    -- IDs
        id as ba_qualifying_life_event_id,
        reviewed_by,
        uploaded_by,
        -- Strings
        event_type,
        status,
        rejection_reason,
        -- Numerics
        -- Booleans
        -- Dates
        event_date,
        reviewed_at as reviewed_date,
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    -- Semi-structured data
    from {{ source('deel_benefits_stream', 'qualifying_life_events') }}
    where "_meta/op" != 'd'
)

select *
from final
