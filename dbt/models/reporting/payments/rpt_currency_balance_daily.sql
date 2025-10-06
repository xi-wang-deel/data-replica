-- rpt_currency_balance_daily.sql

{{
  config(
    materialized = 'table',
    unique_key = 'currency_balance_daily_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with daily_balance as (
    select
        created_at::date as transaction_date,
        currency,
        sum(amount_usd) as sum_amount_usd,
        notional_credit_base_rate
    from {{ ref('client_balance_transactions') }}
    where
        cancelled_at is null
        and transaction_date::date >= '2024-01-01'
    group by all
),

base_currency as (
    select distinct currency
    from daily_balance
),

base_dates_currency as (
    select distinct
        dates.date::date as date,
        currencies.currency,
        case when currencies.currency in ('GBP', 'HKD', 'ILS', 'ZAR') then 365 else 360 end as days_interest_currency
    from {{ ref('dim_date') }} as dates
        cross join base_currency as currencies
    where
        dates.date >= '2024-01-01'
        and dates.date <= current_date()
),

projected_balance_revenue as (
    select
        base_dates.date,
        base_dates.currency,
        base_dates.days_interest_currency,
        coalesce(
            balance.notional_credit_base_rate,
            lag(balance.notional_credit_base_rate) ignore nulls over (partition by base_dates.currency order by base_dates.date)
        ) as notional_credit_base_rate_filled,
        balance.sum_amount_usd,
        sum(balance.sum_amount_usd) over (partition by base_dates.currency order by base_dates.date) as running_sum_amount_usd,
        iff(
            running_sum_amount_usd > 0,
            running_sum_amount_usd * notional_credit_base_rate_filled / base_dates.days_interest_currency,
            0
        ) as projected_balance_revenue
    from base_dates_currency as base_dates
        left join daily_balance as balance
            on
                base_dates.date = balance.transaction_date
                and base_dates.currency = balance.currency
    order by base_dates.date desc
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['currency', 'date']) }} as currency_balance_daily_id,
        -- Strings
        currency,
        -- Numerics
        days_interest_currency,
        notional_credit_base_rate_filled as notional_credit_base_rate,
        sum_amount_usd as eod_net_position_usd,
        running_sum_amount_usd as eod_balance_usd,
        projected_balance_revenue as projected_interest_revenue_usd,
        -- Booleans
        -- Dates
        date as balance_date
        -- Timestamps
    from projected_balance_revenue
)

select *
from final
