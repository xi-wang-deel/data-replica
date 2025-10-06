
{% snapshot payment_snapshot %}

{{ config(
    tags = ['hourly', 'payment_snapshot', 'snapshot'],
    target_schema = 'deel_payment',
    unique_key = 'payment_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select 
    id as payment_id,
    status,
    provider,
    provider_ref,
    amount,
    currency,
    settlement_amount,
    settlement_currency,
    result,
    client_ref,
    fees,
    data,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_payments', 'payment') }}

{% endsnapshot %}
