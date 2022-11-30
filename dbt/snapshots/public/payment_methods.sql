{% snapshot deel_payment_methods_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'method_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as method_id,
    user_id as profile_id,
    organization_id,
    verify_attempts,
    payment_method,
    is_active,
    is_default,
    is_cross_border,
    payload,
    refreshed_at,
    created_at,
    updated_at,
    null::timestamp_tz as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'paymentmethods') }}

{% endsnapshot %}
