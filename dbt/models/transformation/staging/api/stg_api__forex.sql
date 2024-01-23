-- stg_api__forex.sql

{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        conversion_date as effective_at,

        -- Strings
        from_currency,
        to_currency,

        -- Numerics
        rate,

        -- Booleans

        -- Dates

        -- Timestamps
        inserted_at

        -- Semi-structured data
    from {{ source('api', 'forex_rates') }}
)

select *
from final
