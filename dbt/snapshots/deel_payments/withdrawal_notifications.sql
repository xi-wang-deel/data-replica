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
    created_at,
    updated_at,
    _fivetran_deleted
from {{ source('deel_payments', 'withdrawalnotification') }}
where 1 = 2

{% endsnapshot %}
