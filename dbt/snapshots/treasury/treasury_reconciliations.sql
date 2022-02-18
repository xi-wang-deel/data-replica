{% snapshot treasury_reconciliations_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'reconciliation_id',
    strategy = 'check',
    check_cols = 'all',
) }}

select 
    id as reconciliation_id,
    externalfinancialaccountid as external_financial_account_id,
    receiverid as receiver_id,
    explanation,
    type,
    attachments,
    isreconciled as is_reconciled,

    createdat as created_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'reconciliations') }}

{% endsnapshot %}