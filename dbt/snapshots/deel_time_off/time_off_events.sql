{% snapshot deel_time_off__events_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_time_off',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

select
    {{ dbt_utils.star(source('deel_time_off_stream', 'events')) }},
    null as deleted_at
from
    {{ source('deel_time_off_stream', 'events') }}

{% endsnapshot %}
