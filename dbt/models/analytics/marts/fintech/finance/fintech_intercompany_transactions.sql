-- fintech_intercompany_transactions.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        unique_key,
        buyer_reconciliation_id,
        receiver_reconciliation_id,
        buyer_tms_transaction_id,
        receiver_tms_transaction_id,
        buyer_financial_account_id,
        receiver_financial_account_id,
        -- Strings
        buyer_account_name,
        buyer_currency_type,
        buyer_provider,
        buyer_legal_entity_id,
        receiver_provider,
        receiver_legal_entity_id,
        buyer_currency,
        receiver_currency,
        -- Numerics
        buyer_amount,
        buyer_amount_usd,
        receiver_amount,
        receiver_amount_usd,
        buyer_fixed_fee_lc,
        buyer_fixed_fee_usd,
        receiver_fixed_fee_lc,
        receiver_fixed_fee_usd,
        tms_live_rate_buyer_currency_usd,
        tms_live_rate_receiver_currency_usd,
        tms_live_rate_buyer_receiver,
        conversion_fx_impact_receiver_lc,
        conversion_fx_impact_receiver_usd,
        recalculated_provider_fx_rate,
        total_costs_usd,
        unrec_amount_usd,
        -- Booleans
        is_wise,
        is_currency_buyer_receiver_the_same,
        is_buyer_multi_transaction,
        is_receiver_multi_transaction,
        is_buyer_multi_currency_transaction,
        is_receiver_multi_currency_transaction,
        is_buyer_multi_account,
        is_receiver_multi_account,
        is_buyer_multi_entity,
        is_receiver_multi_entity,

        -- Dates
        buyer_created_at,
        receiver_created_at,
        -- Timestamps
        -- Semi-structured data
        buyer_tms_transaction_id_array,
        receiver_tms_transaction_id_array,
        buyer_currency_array,
        receiver_currency_array,
        buyer_account_name_array,
        receiver_account_name_array,
        buyer_provider_array,
        receiver_provider_array,
        buyer_legal_entity_id_array,
        receiver_legal_entity_id_array,
        buyer_financial_account_id_array,
        receiver_financial_account_id_array

    from {{ ref('int_fintech_intercompany_transactions') }}
)

select *
from final
