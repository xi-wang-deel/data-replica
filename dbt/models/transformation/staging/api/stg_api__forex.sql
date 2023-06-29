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
        conversion_date as effective_at,
        from_currency,
        to_currency,
        rate,
        inserted_at
    from {{ source('api', 'forex_rates') }}
)

select *
from final
