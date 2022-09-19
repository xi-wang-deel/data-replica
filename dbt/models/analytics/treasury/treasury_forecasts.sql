{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with conversion as (
    select
        fxt.conversion_date::date as created_at_fx,
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as conv_rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
)

select
    f.forecast_id,
    f.financial_account_id,
    f.forecast_category_id,
    f.forecast_type,
    f.amount,
    ta.currency_code,
    round(f.amount / c.conv_rate, 2) as amount_usd,
    case
        when ta.currency_code = 'USD' then 1
        else c.conv_rate
    end as fx_rate,
    f.forecast_date,
    f.metadata,
    f.created_at
from {{ active_snapshot('treasury_forecasts_snapshot') }} as f
left join {{ ref('dim_treasury_account') }} as ta
    on ta.financial_account_id = f.financial_account_id
left join conversion as c
    on ta.currency_code = c.to_currency
    and f.created_at::date = c.created_at_fx
