-- treasury_forecasts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform'],
    enabled = false
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
)

select
    -- IDs
    f.forecast_id,
    f.financial_account_id,
    f.forecast_category_id,
    -- Strings
    f.forecast_type,
    ta.currency_code,
    -- Numerics
    f.amount,
    round(f.amount / c.fx_rate, 2) as amount_usd,
    case
        when ta.currency_code = 'USD' then 1
        else c.fx_rate
    end as fx_rate,
    -- Booleans

    -- Dates
    f.forecast_date,
    f.created_at
    -- Timestamps

    -- Semi-structured data

from {{ ref('stg_deel_treasury__forecasts') }} as f
    left join {{ ref('dim_treasury_account') }} as ta
        on f.financial_account_id = ta.financial_account_id
    left join conversion as c
        on
            ta.currency_code = c.to_currency
            and f.created_at::date = c.conversion_date
