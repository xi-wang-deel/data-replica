{% snapshot deel_employment__employments_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

select
    {{ dbt_utils.star(source('deel_employment', 'employments')) }},
    null as deleted_at
from
    {{ source('deel_employment', 'employments') }}

{% endsnapshot %}
