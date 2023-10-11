{% snapshot payment_transactions_snapshot %}

{{ config(
    tags = ['bi_daily', 'payment_snapshot', 'snapshot'],
    target_schema = 'deel_payment',
    unique_key = 'payment_transaction_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select 
    id as payment_transaction_id,
    provider,
    provider_ref,
    type,
    account,
    amount,
    currency,
    description,
    data,
    created_at,
    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_payments', 'transaction') }}

{% endsnapshot %}
