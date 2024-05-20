-- fact_treasury_reconciliations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'transform', 'quicksync']
) }}

select
    -- IDs
    r.reconciliation_id,
    r.external_financial_account_id,
    r.receiver_id,
    r.deel_platform_id,
    r.netsuite_journal_entry_id,
    -- Strings
    u.email as reconciled_by,
    r.explanation,
    r.type,
    r.deel_platform_type,
    r.reconciliation_method,
    -- Numerics
    get(get(r.attachments, 0), 'counterPartyAmount')::float as attachment_counter_party_amount,
    get(get(r.attachments, 0), 'counterPartyCurrency')::string as attachment_counter_party_currency,
    get(get(r.attachments, 0), 'amount')::float as attachment_amount,
    get(get(r.attachments, 0), 'fxRate')::float as attachment_fx_rate,
    get(get(r.attachments, 0), 'currency')::string as attachment_currency,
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
