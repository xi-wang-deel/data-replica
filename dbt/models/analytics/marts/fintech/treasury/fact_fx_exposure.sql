-- fact_fx_exposure

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}
--- calculations for Treasury FX Exposure
with total_assets_summary as (
    select
        lbp.currency,
        sum(lbp.balance) as total
    from
        {{ ref('fact_last_treasury_balance_per_day') }} as lbp
    where lbp.date = current_date()
    group by 1
),

total_liabilities as (
    select
        coalesce(con.currency, cli.currency) as currency,
        coalesce(con.amount, 0) + coalesce(cli.amount, 0) as total
    from
        {{ ref('fact_contractor_liabilities') }} as con
        full outer join {{ ref('fact_client_liabilities') }} as cli
            on con.currency = cli.currency
    order by 1
),

summary as (
    select
        tl.currency as currency,
        tl.total as liabilities_total,
        ta.total as assets_total,
        coalesce(ta.total, 0) - coalesce(tl.total, 0) as fx_exposure
    from total_liabilities as tl
        left join total_assets_summary as ta
            on tl.currency = ta.currency
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where conversion_date = current_date()
),

fx_rates as (
    select
        summary.currency,
        summary.fx_exposure,
        1 / b.fx_rate as rate
    from summary
        left join conversion as b
            on summary.currency = b.to_currency
)

select
    -- IDs

    -- Strings
    currency,
    -- Numerics
    fx_exposure as total_exposure_in_local_currency,
    rate as fx_rate,
    sum(fx_exposure * rate) as total_exposure_in_usd
    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data

from fx_rates
where currency != 'USD'
group by 1, 2, 3
order by 1
