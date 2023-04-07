{% snapshot deel_payroll_change_logs__change_log_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_payroll_change_logs',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    {{ dbt_utils.star(source('deel_payroll_change_logs', 'change_log')) }},
    null as deleted_at
from
    {{ source('deel_payroll_change_logs', 'change_log') }}

{% endsnapshot %}
