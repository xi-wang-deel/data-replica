{% snapshot deel_employment__payroll_schedules_snapshot %}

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

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_employment', 'payroll_schedules')) }},
    null as deleted_at
from
    {{ source('deel_employment', 'payroll_schedules') }}

{% endsnapshot %}
