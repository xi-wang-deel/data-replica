-- financial_account_locks

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        financial_account_lock_id,
        financial_account_id,

        -- Strings

        -- Numerics
        opening_balance,
        closing_balance,
        balance_diff,
        transactions_count,
        transactions_total,
        balance_transactions_diff,
        balance_transactions_match,
        netsuite_primary_booking_closing_balance,
        netsuite_secondary_booking_closing_balance,
        statement_closing_balance,

        -- Booleans
        is_locked,

        -- Dates
        month,
        first_date_match_positive,
        last_lock_date,

        -- Timestamps
        created_at,
        updated_at

        -- semi-structured data
    from {{ ref('int_financial_account_locks') }}
)
select *
from final