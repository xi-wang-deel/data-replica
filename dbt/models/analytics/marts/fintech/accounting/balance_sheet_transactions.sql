-- balance_sheet_transactions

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
        transaction_id,
        journal_entry_id,

        -- Strings
        account_name,
        account_type,
        account_description,
        transaction_type,
        subsidiary_name,

        -- Numerics
        account_number,
        transaction_year,
        usd_amount,
        -- Booleans

        -- Dates
        -- Timestamps
        transaction_date,
        reversal_date,
        posting_date

        -- Semi-structured data
    from {{ ref('int_netsuite_balance_sheet_transactions') }}
)

select *
from final
