-- fact_treasury_reconciliations

{{ config(
    materialized = 'view',
    unique_key = 'reconciliation_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}

with final as (
    select
    -- IDs
        reconciliation_id,
        external_financial_account_id,
        receiver_id,
        sender_id,
        return_id,
        deel_platform_id,
        deel_platform_oid,
        netsuite_journal_entry_id,
        -- Strings
        reconciled_by,
        explanation,
        type,
        deel_platform_type,
        reconciliation_method,
        -- Numerics
        attachment_counter_party_amount,
        attachment_counter_party_currency,
        attachment_amount,
        attachment_fx_rate,
        attachment_currency,
        -- Booleans
        is_reconciled,
        is_processed,
        -- Dates
        -- Timestamps
        created_at,
        reconciled_at
    -- Semi-structured data

    from {{ ref('int_treasury_reconciliations') }}
)

select *
from final
