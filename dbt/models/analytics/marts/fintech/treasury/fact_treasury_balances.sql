-- fact_treasury_balances.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

select
    -- IDs
    tb.balance_id,
    tb.financial_account_key,
    tb.financial_account_id,
    -- Strings
    tu.email as creator_email,
    tb.creator_type,
    tb.provider,
    tb.name,
    tb.currency,
    -- Numerics
    tb.balance,
    tb.usd_balance,
    -- Booleans

    -- Dates

    -- Timestamps
    tb.created_at,
    tb._fivetran_deleted,
    tb._fivetran_synced
    -- Semi-structured data

from {{ ref('stg_deel_treasury__date_balances') }} as tb
    left join {{ ref('stg_deel_treasury__users') }} as tu
        on tb.creator_user_id = tu.user_id
