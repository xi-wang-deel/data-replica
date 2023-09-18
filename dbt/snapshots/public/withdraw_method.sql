{% snapshot withdraw_method_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'withdraw_method_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as withdraw_method_id,
    payment_method,
    user_id as profile_id,
    integration_id,
    payload,
    is_default,
    status,

    created_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'withdraw_method') }}

{% endsnapshot %}
