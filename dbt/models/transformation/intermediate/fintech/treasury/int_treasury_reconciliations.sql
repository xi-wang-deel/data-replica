-- int_treasury_reconciliations.sql

{{ config(
    materialized = 'table',
    unique_key = 'reconciliation_id',
    schema = 'fintech',
    tags = ['quicksync']
) }}

select
    -- IDs
    r.reconciliation_id,
    r.external_financial_account_id,
    r.receiver_id,
    r.deel_platform_id,
    r.netsuite_journal_entry_id,
    r.payments_transaction_id,
    -- Strings
    u.email as reconciled_by,
    r.explanation,
    r.type,
    r.deel_platform_type,
    r.reconciliation_method,
    -- Numerics
    r.attachment_counter_party_amount,
    r.attachment_counter_party_currency,
    r.attachment_amount,
    r.attachment_fx_rate,
    r.attachment_currency,
    -- Booleans
    r.is_reconciled,
    -- Dates
    -- Timestamps
    r.created_at,
    r.reconciled_at
    -- Semi-structured data

from {{ ref('stg_deel_treasury__reconciliations') }} as r
    left join {{ ref('stg_deel_treasury__users') }} as u
        on r.reconciled_by_id = u.user_id
