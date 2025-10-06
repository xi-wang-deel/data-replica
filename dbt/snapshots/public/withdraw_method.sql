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
    null::number as integration_id,
    payload,
    is_default,
    status,

    created_at::timestamp_ntz as created_at,
    deleted_at::timestamp_tz as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'withdraw_method') }}

{% endsnapshot %}
