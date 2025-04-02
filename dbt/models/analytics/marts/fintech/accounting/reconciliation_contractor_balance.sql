-- reconciliation_contractor_balance

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        profile_id,

        -- Strings
        source,

        -- Numerics
        platform_balance_usd,
        ns_balance_usd,
        diff_usd,
        abs_diff_usd,
        platform_daily_transaction_amount_usd,
        ns_daily_transaction_amount_usd,

        -- Booleans
        is_amount_consistent,
        is_month_last_day_or_now,

        -- Dates
        balance_date

        -- Timestamps

        -- Semi-structured data

    from {{ ref('int_netsuite_reconciliation_contractor_balance') }}
)

select *
from final
