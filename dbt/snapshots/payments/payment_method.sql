{% snapshot payment_method_snapshot %}

{{ config(
    tags = ['daily', 'payment_snapshot', 'snapshot'],
    target_schema = 'deel_payment',
    unique_key = 'method_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    m.id as method_id,
    m.client_ref as profile_id, -- This should be an int
    m.stage,
    m.data,
    m.status,
    m.provider,
    m.provider_ref,
    m.default as is_default,
    m.created_at,
    m.updated_at,
    m.deleted_at,
    m._fivetran_deleted,
    m._fivetran_synced
from
    {{ source('deel_payments', 'method') }} m
where
    m.stage = 'PROD'

{% endsnapshot %}
