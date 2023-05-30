{% snapshot deel_public__work_statements_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}


select
    {{ dbt_utils.star(source('deel_public', 'workstatements')) }},
    null as deleted_at
from
    {{ source('deel_public', 'workstatements') }}
where 1 = 2

{% endsnapshot %}
