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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'liabilities_calendars') }}
    where
        "_meta/op" != 'd'
)

select *
from final
