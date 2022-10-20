{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with balances_snapshot as (
    select *
    from {{ active_snapshot('treasury_balances_snapshot') }}
),

forex_daily as (
    select *
    from {{ ref('fact_forex') }}
),

dim_date as (
    select *
    from {{ ref('dim_date') }}
),

last_balance_daily as (
    select *
    from balances_snapshot
    --take most recent record per account per day
    qualify row_number() over (
        partition by
            financial_account_key,
            date_trunc('day', created_at)
        order by balance_id desc
    )
        = 1
),

last_balance_calendar_daily as (
     select
        dim_date.date,
        last_balance_daily.*
    from
        dim_date
    left join last_balance_daily
        on date_trunc('day', last_balance_daily.created_at) <= dim_date.date
    where dim_date.date between '2020-11-12' and current_date()
    --take closest record to the calendar day
    qualify row_number() over (
        partition by
            dim_date.date,
            last_balance_daily.financial_account_key
        order by last_balance_daily.created_at desc
    ) = 1
),

final as (
    select
    last_balance_calendar_daily.date,
    last_balance_calendar_daily.created_at,
    last_balance_calendar_daily.balance_id,
    last_balance_calendar_daily.creator_type,
    last_balance_calendar_daily.financial_account_key,
    last_balance_calendar_daily.financial_account_id,
    last_balance_calendar_daily.balance,
    last_balance_calendar_daily.provider,
    last_balance_calendar_daily.name,
    last_balance_calendar_daily.currency,
    --fx conversion: convert fiat with daily rate and take the tms one for crypto
    coalesce(
        last_balance_calendar_daily.balance / forex_daily.fx_rate,
        last_balance_calendar_daily.usd_balance
    )::number(38,2) as balance_usd,
    coalesce(
        forex_daily.fx_rate,
        iff(last_balance_calendar_daily.usd_balance = 0,
            null,
            last_balance_calendar_daily.balance / last_balance_calendar_daily.usd_balance
        )
    )::number(38,2) as fx_rate,
    -- get first balance and last balance per month+account
    case
        when row_number() over (
            partition by
                last_balance_calendar_daily.financial_account_key,
                date_trunc('month', last_balance_calendar_daily.date)
            order by last_balance_calendar_daily.date asc
        ) = 1
            then 'First'
        when row_number() over (
            partition by
                last_balance_calendar_daily.financial_account_key,
                date_trunc('month', last_balance_calendar_daily.date)
            order by last_balance_calendar_daily.date desc
        ) = 1
            then 'Last'
    end as balance_monthly_phase
    from last_balance_calendar_daily
    left join forex_daily
        on last_balance_calendar_daily.currency = forex_daily.to_currency
            and last_balance_calendar_daily.date = forex_daily.conversion_date
)

select *
from final
