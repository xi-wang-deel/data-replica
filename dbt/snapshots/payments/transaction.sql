
{% snapshot payment_transactions_snapshot %}

{{ config(
    tags = ['payment_transactions_snapshot', 'snapshot'],
    target_schema = 'deel_payment',
    unique_key = 'payment_transaction_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}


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
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_payments', 'transaction') }}

{% endsnapshot %}