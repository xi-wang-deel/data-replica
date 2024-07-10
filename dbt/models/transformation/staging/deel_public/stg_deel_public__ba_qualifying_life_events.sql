-- stg_deel_public__ba_qualifying_life_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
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
        created_at,
        updated_at
    -- Semi-structured data
    from {{ source('deel_benefits', 'qualifying_life_events') }}
    where _fivetran_deleted = false
)

select *
from final
