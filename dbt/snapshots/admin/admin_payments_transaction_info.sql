{% snapshot admin_payments_transaction_info_snapshot %}

{{ config(
    tags = ['hourly', 'admin_snapshot', 'snapshot'],
    target_schema = 'deel_admin',
    unique_key = 'payments_transaction_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    payments_transaction_id,
    payment_type,
    review_status,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_admin', 'payments_transaction_info') }}

{% endsnapshot %}
