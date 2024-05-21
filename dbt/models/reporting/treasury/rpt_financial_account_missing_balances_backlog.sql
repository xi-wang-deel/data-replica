-- rpt_financial_account_missing_balances_backlog.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['bi_daily']
) }}

with

base_missing_balance as (
    select
        financial_account_id,
        balance_id,
        balance_creation_status,
        balance_creation_status_agg,
        balance_at,
        balance_created_at
    from {{ ref('fact_treasury_missing_balances') }}
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['dd.date', 'mb.financial_account_id', 'mb.balance_at']) }} as missing_balance_backlog_id,
        mb.financial_account_id,
        mb.balance_id,

        -- Strings
        mb.balance_creation_status,
        mb.balance_creation_status_agg,

        -- Numerics
        -- Booleans
        last_day(dd.date) = dd.date as is_eom,

        -- Dates
        dd.date as ref_date,
        mb.balance_at,
        mb.balance_created_at
    -- Timestamps
    -- Semi-structured data

    from {{ ref('dim_date') }} as dd
        left join base_missing_balance as mb
            on
                dd.date >= mb.balance_at
                and (dd.date <= mb.balance_created_at or mb.balance_created_at is null)
    where
        dd.date <= (select max(balance_at) from base_missing_balance)
)

select *
from final
