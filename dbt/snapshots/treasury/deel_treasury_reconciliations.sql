{% snapshot treasury_reconciliation_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'reconciliation_id',
    strategy = 'check',
    check_cols = 'all',
) }}

select
    id as reconciliation_id,
    type,
    isreconciled as is_reconciled,
    netsuitejournalentryid as netsuite_journal_entry_id,

    createdat as created_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'reconciliations') }}
where 1 = 2
{% endsnapshot %}