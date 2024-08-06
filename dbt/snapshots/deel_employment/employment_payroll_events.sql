{% snapshot deel_employment__employment_payroll_events_snapshot %}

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
    {{ dbt_utils.star(source('deel_employment', 'employment_payroll_events')) }}
from
    {{ source('deel_employment', 'employment_payroll_events') }}

{% endsnapshot %}
