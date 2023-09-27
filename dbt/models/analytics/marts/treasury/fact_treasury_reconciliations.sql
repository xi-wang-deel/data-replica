{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'transform', 'quicksync']
) }}

select
    -- IDs
    reconciliation_id,
    external_financial_account_id,
    receiver_id,
    deel_platform_id,
    netsuite_journal_entry_id,
    -- Strings
    explanation,
    type,
    deel_platform_type,
    -- Numerics
    get(get(attachments,0), 'counterPartyAmount')::float as attachment_counter_party_amount,
    get(get(attachments,0), 'counterPartyCurrency')::string as attachment_counter_party_currency,
    get(get(attachments,0), 'amount')::float as attachment_amount,
    get(get(attachments,0), 'fxRate')::float as attachment_fx_rate,
    get(get(attachments,0), 'currency')::string as attachment_currency,
    -- Booleans
    is_reconciled,
    -- Dates

    -- Timestamps
    created_at
    -- Semi-structured data

from {{ ref('stg_deel_treasury__reconciliations') }}
