{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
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
    f.forecast_id,
    f.financial_account_id,
    f.forecast_category_id,
    f.forecast_type,
    f.amount,
    ta.currency_code,
    round(f.amount / c.fx_rate, 2) as amount_usd,
    case
        when ta.currency_code = 'USD' then 1
        else c.fx_rate
    end as fx_rate,
    f.forecast_date,
    f.metadata,
    f.created_at
from {{ active_snapshot('treasury_forecasts_snapshot') }} as f
left join {{ ref('dim_treasury_account') }} as ta
    on ta.financial_account_id = f.financial_account_id
left join conversion as c
    on ta.currency_code = c.to_currency
    and f.created_at::date = c.conversion_date
