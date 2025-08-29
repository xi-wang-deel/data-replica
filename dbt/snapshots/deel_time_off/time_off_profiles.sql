{% snapshot deel_time_off__profiles_snapshot %}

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
    {{ dbt_utils.star(source('deel_time_off_stream', 'profiles')) }},
    null as deleted_at
from
    {{ source('deel_time_off_stream', 'profiles') }}

{% endsnapshot %}
