{% snapshot deel_employment__employment_payroll_events_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    {{ dbt_utils.star(source('deel_employment', 'employment_payroll_events')) }},
    null as deleted_at
from
    {{ source('deel_employment', 'employment_payroll_events') }}

{% endsnapshot %}
