-- client_balances_daily

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        client_balances_daily_id,

        -- Strings
        organization_id,
        currency,

        -- Numerics
        general_funds_usd,
        general_funds_lc,
        eor_early_invoicing_funds_usd,
        eor_early_invoicing_funds_lc,
        prepaid_billing_credits_balance_usd,
        deel_granted_credits_balance_usd,

        -- Booleans
        is_last_day_month,
        has_negative_balance,

        -- Dates
        balance_date,

        -- Timestamps
        loaded_at

    from {{ ref('int_client_balances_daily') }}
)

select * from final
