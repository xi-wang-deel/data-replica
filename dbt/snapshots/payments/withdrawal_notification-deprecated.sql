{% snapshot withdrawal_notification_snapshot %}

{{ config(
    tags = ['hourly', 'payment_snapshot', 'snapshot'],
    target_schema = 'deel_payment',
    unique_key = ' withdrawal_notification_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled


select
    id as withdrawal_notification_id,
    payment_id,
    provider,
    external_ref,
    notification_type,
    ops_review_status,
    notes,
    data,
    rfi_type,
    is_known_error,
    completed_at,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_payments', 'withdrawalnotification') }}

{% endsnapshot %}
