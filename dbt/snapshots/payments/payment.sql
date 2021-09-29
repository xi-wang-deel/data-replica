
{% snapshot payment_snapshot %}

{{ config(
    tags = ['payment_snapshot', 'snapshot'],
    target_schema = 'deel_payment',
    unique_key = 'payment_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}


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
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_payments', 'payment') }}

{% endsnapshot %}