-- fact_last_treasury_balance_per_day.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

select
    -- IDs
    balance_id,
    creator_user_id,
    financial_account_id,

    -- Strings
    creator_type,
    financial_account_key,
    provider,
    name,
    currency,
    case
        when
            row_number() over (
                partition by
                    financial_account_key,
                    date_trunc('month', balance_date)
                order by balance_date asc
            ) = 1
            then 'First'
        when
            row_number() over (
                partition by
                    financial_account_key,
                    date_trunc('month', balance_date)
                order by balance_date desc
            ) = 1
            then 'Last'
    end as balance_monthly_phase,

    -- Numerics
    balance,
    usd_balance,
    iff(usd_balance = 0, null, balance / usd_balance)::number(38, 2) as fx_rate,

    -- Booleans

    -- Dates

    -- Timestamps
    balance_date as date,
    created_at


from
    {{ ref('stg_deel_treasury__date_balances') }}
qualify
    row_number() over (partition by financial_account_id, date_trunc(day, date) order by date desc) = 1
