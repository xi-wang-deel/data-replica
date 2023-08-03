{% snapshot invoice_payments_transactions_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "invoice_id || ' - ' || payments_transaction_id",
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select 
    invoice_id,
    payments_transaction_id,

    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'invoice_payments_transactions') }}
where _fivetran_deleted = false
{% endsnapshot %}
