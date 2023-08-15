{% snapshot deel_public__payroll_packages_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'payroll_packages')) }}
from
    {{ source('deel_public', 'payroll_packages') }}

{% endsnapshot %}
