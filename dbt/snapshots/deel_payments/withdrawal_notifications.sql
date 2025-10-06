{% snapshot deel_payments__withdrawal_notifications_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_payments',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    id,
    payment_id,
    ops_review_status,
    payment_status,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at,
    "_meta/op" = 'd' as _fivetran_deleted
from {{ source('deel_payments_stream', 'withdrawalnotification') }}

{% endsnapshot %}
