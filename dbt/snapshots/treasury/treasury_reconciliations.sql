{% snapshot treasury_reconciliations_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'reconciliation_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
) }}

select
    id as reconciliation_id,
    externalfinancialaccountid as external_financial_account_id,
    receiverid as receiver_id,
    explanation,
    type,
    attachments,
    isreconciled as is_reconciled,
    deelplatformid as deel_platform_id, --
    deelplatformtype as deel_platform_type,
    netsuitejournalentryid as netsuite_journal_entry_id,

    createdat as created_at,
    deletedat as deleted_at,
    updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'reconciliations') }}

{% endsnapshot %}