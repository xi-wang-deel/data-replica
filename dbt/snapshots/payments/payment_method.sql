{% snapshot payment_method_snapshot %}

{{ config(
    tags = ['payment_snapshot', 'snapshot'],
    target_schema = 'deel_payment',
    unique_key = 'method_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}


select
    id as method_id,
    client_ref as profile_id,
    stage,
    data,
    status,
    provider,
    provider_ref,
    mm.default as is_default,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('postgres_rds_payments', 'method') }} mm

{% endsnapshot %}