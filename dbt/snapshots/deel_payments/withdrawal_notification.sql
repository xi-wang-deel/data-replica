{% snapshot deel_payments__withdrawal_notification_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_payments',
    unique_key = ' id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled. New snapshot is deel_public__withdrawals_snapshot

select
    {{ dbt_utils.star(source('deel_payments', 'withdrawalnotification')) }}
from
    {{ source('deel_payments', 'withdrawalnotification') }}

{% endsnapshot %}
