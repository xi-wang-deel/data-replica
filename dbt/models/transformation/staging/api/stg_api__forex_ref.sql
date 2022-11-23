{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['hourly']
  )
}}

select
    conversion_date as effective_at,
    from_currency,
    to_currency,
    rate,
    inserted_at
from {{ source('api', 'forex_rates') }}
