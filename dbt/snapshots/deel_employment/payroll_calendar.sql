{% snapshot deel_employment__payroll_calendar_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    {{ dbt_utils.star(source('deel_employment', 'payroll_calendar')) }},
    null as deleted_at
from
    {{ source('deel_employment', 'payroll_calendar') }}

{% endsnapshot %}
