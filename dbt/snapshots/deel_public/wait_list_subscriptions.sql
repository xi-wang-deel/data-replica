{% snapshot deel_public__wait_list_subscriptions_snapshot %}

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

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_public', 'wait_list_subscriptions')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_public', 'wait_list_subscriptions') }}

{% endsnapshot %}
