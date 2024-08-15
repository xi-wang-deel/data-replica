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
        {{ dbt_utils.generate_surrogate_key(['currency', 'date']) }} as unique_key,
        currency,
        credit_base_rate,
        debit_base_rate,
        to_date(date, 'DD-MON-YY') as date,
        updated_at,
        not coalesce(
            currency = 'JPY'
            and debit_base_rate = 0.16, false
        ) as is_valid -- TODO: remove this column after the fix directly in the data ingestion
    from {{ source('api', 'interest_rates') }}
    where is_valid = true
)

select *
from final
