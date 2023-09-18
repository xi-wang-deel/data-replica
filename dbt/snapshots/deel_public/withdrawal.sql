{% snapshot deel_public__withdrawal_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled. New snapshot is deel_payments__withdrawal_notifications_snapshot

select
    {{ dbt_utils.star(source('deel_public', 'withdrawal')) }},
    null as deleted_at
from
    {{ source('deel_public', 'withdrawal') }}

{% endsnapshot %}
