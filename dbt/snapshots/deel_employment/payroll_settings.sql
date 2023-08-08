{% snapshot deel_employment__payroll_settings_snapshot %}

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
    {{ dbt_utils.star(source('deel_employment', 'payroll_settings')) }},
    null as deleted_at
from
    {{ source('deel_employment', 'payroll_settings') }}

{% endsnapshot %}
