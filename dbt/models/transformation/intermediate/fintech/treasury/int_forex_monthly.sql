-- int_forex_monthly.sql

{{
  config(
    materialized = 'table',
    unique_key = 'forex_id',
    schema = 'treasury',
    tags = ['daily']
  )
}}

with conversion as (
    select
        date_trunc(month, fx.effective_at) as conversion_month,
        fx.from_currency,
        fx.to_currency,
        avg(fx.rate) as monthly_fx_rate
    from {{ ref('stg_api__forex') }} as fx
    group by 1, 2, 3
)

select
    {{ dbt_utils.generate_surrogate_key(['conversion_month', 'from_currency', 'to_currency']) }} as forex_id,

    conversion_month,
    from_currency,
    to_currency,
    monthly_fx_rate
from conversion
