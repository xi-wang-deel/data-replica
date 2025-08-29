{% snapshot deel_time_off__approvals_snapshot %}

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

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_time_off_stream', 'time_off_approvals')) }}
from
    {{ source('deel_time_off_stream', 'time_off_approvals') }}

{% endsnapshot %}
