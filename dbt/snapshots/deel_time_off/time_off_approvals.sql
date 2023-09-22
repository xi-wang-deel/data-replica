{% snapshot deel_time_off__approvals_snapshot %}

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
    {{ dbt_utils.star(source('deel_time_off', 'time_off_approvals')) }},
    null as deleted_at
from
    {{ source('deel_time_off', 'time_off_approvals') }}

{% endsnapshot %}
