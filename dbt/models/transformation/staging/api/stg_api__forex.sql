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
        {{ dbt_utils.generate_surrogate_key(['from_currency', 'to_currency', 'conversion_date']) }} as unique_key,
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
    qualify row_number() over (partition by unique_key order by effective_at desc) = 1 -- removes 2022 duplicates

)

select *
from final
