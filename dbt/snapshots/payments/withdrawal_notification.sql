{% snapshot withdrawal_notification_snapshot %}

{{ config(
    tags = ['payment_snapshot', 'snapshot'],
    target_schema = 'deel_payment',
    unique_key = ' withdrawal_notification_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}


select
    id as withdrawal_notification_id,
    payment_id,
    provider,
    external_ref,
    notification_type,
    ops_review_status,
    notes,
    data,
    completed_at,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('deel_payments', 'withdrawalnotification') }}

{% endsnapshot %}