-- fintech_margin_refund_payin

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

select
    -- IDs
    payin_refund_id,
    invoice_id,
    invoice_oid,
    client_profile_id,
    organization_id,
    financial_account_id,
    financial_transaction_id,
    netsuite_journal_entry_id,
    reconciliation_id,
    withdrawal_id,
    transaction_id,
    -- Strings
    deel_platform_type,
    payment_method,
    status,
    type,
    name,
    provider,
    currency,
    payment_currency,
    tms_currency,
    account_currency,
    transaction_type,
    refund_source,
    client_balance_currency,
    -- Numerics
    tms_fx_rate,
    settlement_amount,
    settlement_amount_usd,
    amount,
    amount_usd,
    payment_amount,
    payment_amount_usd,
    fee,
    fee_usd,
    fx_payin_spread,
    fx_payin_spread_usd,
    fintech_revenue,
    fintech_revenue_usd,
    fintech_revenue_reconciliation,
    fintech_revenue_reconciliation_usd,
    deposit_refund_from_client_balance,
    deposit_refund_from_client_balance_usd,
    refund_from_client_balance,
    refund_from_client_balance_usd,
    adjustment_from_client_balance,
    adjustment_from_client_balance_usd,
    net_payment_amount,
    net_payment_amount_usd,
    total_fees,
    total_fees_usd,
    tms_cashin,
    tms_cashin_usd,
    tms_cashout,
    tms_cashout_usd,
    net_tms_cashout,
    net_tms_cashout_usd,
    fintech_margin,
    fintech_margin_usd,
    fintech_cost_reconciliation,
    fintech_cost_reconciliation_usd,
    credit_note_amount_diff_lc,
    credit_note_amount_diff_usd,

    -- Booleans
    is_paired_tms_transaction,
    is_paired_client_balance,
    is_paired,
    is_currency_consistent,
    is_amount_consistent,
    is_credit_note_amount_lc_consistent,
    has_incoming_transaction,
    is_possible_double_refund,
    unique_invoice_filter,
    -- Dates
    issued_at,
    paid_at,

    -- Timestamps
    _fivetran_synced
    -- Semi-structured data
from {{ ref('int_fintech_refund_payin') }}
