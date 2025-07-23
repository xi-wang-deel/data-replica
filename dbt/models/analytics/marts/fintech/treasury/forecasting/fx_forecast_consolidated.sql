-- fx_forecast_consolidated

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with ic_payment as (
    select *

    from {{ ref('fx_forecast_ic_payment') }}
),

eor_payroll as (
    select *

    from {{ ref('fx_forecast_eor') }}
),

gp_payroll as (
    select *

    from {{ ref('fx_forecast_gp') }}
),

open_fx_orders as (
    select *

    from {{ ref('fx_forecast_open_orders') }}
),

unioned as (
    select *
    from ic_payment
    union all
    select *
    from eor_payroll
    union all
    select *
    from gp_payroll
    union all
    select *
    from open_fx_orders
),

final as (
    select
    -- IDs
        unique_key,

        -- Strings
        forecast_type,
        direction,
        currency,

        -- Numerics
        forecast_amount_lc,
        forecast_amount_usd,
        iff(direction = 'OUTGOING', forecast_amount_lc * -1, forecast_amount_lc) as signed_forecast_amount_lc,
        iff(direction = 'OUTGOING', forecast_amount_usd * -1, forecast_amount_usd) as signed_forecast_amount_usd,
        fact_amount_lc,
        fact_amount_usd,
        iff(direction = 'OUTGOING', fact_amount_lc * -1, fact_amount_lc) as signed_fact_amount_lc,
        iff(direction = 'OUTGOING', fact_amount_usd * -1, fact_amount_usd) as signed_fact_amount_usd,

        -- Booleans

        -- Dates
        forecast_date

    -- Timestamps

    -- Semi-structured data

    from unioned
)

select * from final
