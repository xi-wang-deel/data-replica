-- int_treasury_reconciliations_change_after_migration

{{ config(
    materialized = 'table',
    unique_key = 'reconciliation_id',
    schema = 'fintech',
    tags = ['hourly']
) }}

with treasury_reconciliations as (
    select *
    from {{ ref('stg_deel_treasury__reconciliations') }}
    where created_at >= '2025-06-27' -- First date from which the snapshot model was saved
),

last_reconciliation_change as (
    select
        reconciliation_id,
        max(updated_at) as last_change_recorded_at

    from {{ ref('int_treasury_reconciliations_snapshot_changes') }}
    group by all
),

netsuite_transactions as (
    select
        journal_entry_id,
        transaction_id,
        min(transaction_created_at) as transaction_created_at

    from {{ ref('int_netsuite_transaction_lines') }}
    where transaction_created_at >= '2025-06-27' -- First date from which the snapshot model was saved
    group by all
),

joined as (
    select
        r.reconciliation_id,
        ns.transaction_created_at as netsuite_transaction_created_at,
        s.last_change_recorded_at,
        datediff('hours', ns.transaction_created_at, s.last_change_recorded_at) as hours_migration_to_change,
        iff(s.last_change_recorded_at > ns.transaction_created_at, true, false) as is_reconciliation_modified_after_migration

    from treasury_reconciliations as r
        left join netsuite_transactions as ns on r.netsuite_journal_entry_id = ns.transaction_id
        left join last_reconciliation_change as s on r.reconciliation_id = s.reconciliation_id
),

final as (
    select
        -- IDs
        reconciliation_id,

        -- Strings

        -- Numerics
        hours_migration_to_change,

        -- Booleans
        is_reconciliation_modified_after_migration,

        -- Dates

        -- Timestamps
        netsuite_transaction_created_at,
        last_change_recorded_at

        -- Semi-structured data

    from joined
)

select *
from final
