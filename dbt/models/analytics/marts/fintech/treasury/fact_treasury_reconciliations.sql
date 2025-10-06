-- fact_treasury_reconciliations

{{ config(
    materialized = 'table',
    unique_key = 'reconciliation_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}

with treasury_reconciliations_change_after_migration as (
    select
        reconciliation_id,
        is_reconciliation_modified_after_migration,
        netsuite_transaction_created_at,
        last_change_recorded_at,
        hours_migration_to_change

    from {{ ref('int_treasury_reconciliations_change_after_migration') }}
),

final as (
    select
    -- IDs
        r.reconciliation_id,
        r.external_financial_account_id,
        r.receiver_id,
        r.sender_id,
        r.return_id,
        r.deel_platform_id,
        r.deel_platform_oid,
        r.netsuite_journal_entry_id,
        -- Strings
        r.reconciled_by,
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
        rcm.hours_migration_to_change,
        -- Booleans
        r.is_reconciled,
        r.is_processed,
        rcm.is_reconciliation_modified_after_migration,
        -- Dates
        -- Timestamps
        r.created_at,
        r.reconciled_at,
        rcm.netsuite_transaction_created_at,
        rcm.last_change_recorded_at
        -- Semi-structured data

    from {{ ref('int_treasury_reconciliations') }} as r
    left join treasury_reconciliations_change_after_migration as rcm
        on r.reconciliation_id = rcm.reconciliation_id
)

select *
from final
