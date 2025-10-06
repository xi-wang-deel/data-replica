{% snapshot deel_public__withdrawals_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id,
    status,
    created_at::timestamp_ntz as created_at,
    paid_at::timestamp_tz as paid_at,
    updated_at::timestamp_tz as updated_at,
    "_meta/op" = 'd' as _fivetran_deleted
from
    {{ source('deel_public_stream', 'withdrawal') }}

{% endsnapshot %}
