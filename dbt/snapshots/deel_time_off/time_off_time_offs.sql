{% snapshot deel_time_off__time_offs_snapshot %} -- noqa: PRS

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_time_off',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    {{ dbt_utils.star(source('deel_time_off_stream', 'time_offs')) }}
from
    {{ source('deel_time_off_stream', 'time_offs') }}

{% endsnapshot %}
