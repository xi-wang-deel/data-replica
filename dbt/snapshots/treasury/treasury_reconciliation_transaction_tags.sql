{% snapshot treasury_reconciliation_transaction_tags_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'reconciliation_transaction_tag_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}


-- this snapshot is disabled

select
    id as reconciliation_transaction_tag_id,
    tagid as tag_id,
    reconciliationid as reconciliation_id,

    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'reconciliation_transaction_tags') }}

{% endsnapshot %}
