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
        parent_account_number,
        reversal_transaction_id,

        -- Strings
        account_name,
        account_type,
        account_description,
        account_subsidiary_full_name,
        account_subsidiary_name,
        transaction_type,
        transaction_subsidiary_name,
        transaction_subsidiary_full_name,
        currency,
        account_category,
        subsidiary_currency,
        transaction_line_memo,

        -- Numerics
        account_number,
        transaction_year,
        usd_amount,
        lc_amount,
        subsidiary_currency_amount,
        -- Booleans

        -- Dates
        -- Timestamps
        transaction_date,
        reversal_date,
        posting_date,
        _fivetran_synced

        -- Semi-structured data
    from {{ ref('int_netsuite_balance_sheet_transactions') }}
)

select *
from final
