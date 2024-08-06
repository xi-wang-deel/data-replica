{% snapshot deel_employment__payroll_settings_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true,
    enabled = true
  )
}}

select
    {{ dbt_utils.star(source('deel_employment', 'payroll_settings')) }}
from
    {{ source('deel_employment', 'payroll_settings') }}

{% endsnapshot %}
