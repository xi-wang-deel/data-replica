{{
  config(
    materialized = 'table',
    unique_key = 'forex_id',
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with conversion as (
    select
        date_trunc('day', fx.effective_at) as conversion_date,
        fx.from_currency,
        fx.to_currency,
        avg(fx.rate) as fx_rate
    from {{ ref('stg_api__forex') }} as fx
    group by 1, 2, 3
)

select
    {{ dbt_utils.generate_surrogate_key(['conversion_date', 'from_currency', 'to_currency']) }} as forex_id,

    conversion_date,
    from_currency,
    to_currency,
    fx_rate
from conversion
