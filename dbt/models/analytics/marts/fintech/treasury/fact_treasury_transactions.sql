-- fact_treasury_transactions

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['quicksync']
) }}

with final as (
    select
        -- IDS
        financial_transaction_id,
        financial_account_id,
        reconciliation_id,
        provider_ref,
        account_no,
        payment_transaction_id,
        -- Strings
        currency,
        creator_type,
        creator_email,
        description,
        provider,
        direction,
        connectivity_type,
        counter_party_currency,
        provider_tax_fee_currency,
        -- Numerics
        amount,
        usd_amount,
        fee,
        tax_fee,
        market_fx_rate,
        provider_tax_fee,
        counter_party_amount,
        provider_official_fx_rate,
        provider_fx_rate,
        provider_rate,
        -- Booleans
        is_last_transaction_per_financial_account,
        is_reconciled_within_window,
        is_grouped_reconciliation,
        has_duplicate_payment_transaction_id,
        -- Dates

        -- Timestamps
        reconciliation_created_at,
        created_at,
        deleted_at,
        transaction_value_date,
        transaction_as_of_date,
        transaction_as_of_date_time,
        uploaded_at

    from {{ ref('int_treasury_transactions') }}
)

select *
from final
