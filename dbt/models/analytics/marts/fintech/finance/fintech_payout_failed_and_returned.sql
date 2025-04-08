-- fintech_payout_failed_and_returned

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        financial_transaction_id_payout,
        reconciliation_id_payout,
        document_id,
        financial_transaction_id_return,
        reconciliation_id_return,

        -- Strings
        document_type,
        document_status,
        bank_account_payout,
        direction_payout,
        tms_type_payout,
        currency_payout,
        document_type_return,
        direction_return,
        tms_type_return,
        currency_return,

        -- Numerics
        amount_payout_lc,
        amount_payout_usd,
        fixed_fee_payout_lc,
        amount_return_lc,
        amount_return_usd,
        fixed_fee_return_lc,
        cost_estimation_lc,
        total_cost_lc,
        total_cost_usd,
        perc_total_cost_usd,
        days_payout_return,

        -- Booleans
        is_doc_type_consistent,
        is_doc_id_consistent,
        is_currency_consistent,
        is_bank_account_consistent,

        -- Dates
        -- Timestamps
        created_at_payout,
        created_at_return
    -- Semi-structured data
    from {{ ref('int_fintech_payout_failed_and_returned') }}
)

select * from final
