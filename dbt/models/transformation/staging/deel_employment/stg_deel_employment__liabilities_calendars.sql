-- stg_deel_employment__liabilities_calendars.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as liabilities_calendar_id,
        third_party_id,

        -- Strings
        name,

        -- Numerics

        -- Booleans
        active as is_active,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'liabilities_calendars') }}
    where
        _fivetran_deleted = false
)

select *
from final
