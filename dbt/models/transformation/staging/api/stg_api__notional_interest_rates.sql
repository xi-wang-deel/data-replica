-- stg_api__notional_interest_rates.sql

{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['hourly']
  )
}}

with final as (
    select
        currency,
        credit_base_rate,
        debit_base_rate,
        date,
        updated_at
    from {{ source('api', 'interest_rates') }}
)

select *
from final
