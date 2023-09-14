{% snapshot deel_public__eor_employee_file_submission_snapshot %}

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
    {{ dbt_utils.star(source('deel_public', 'eor_employee_file_submission')) }},
    null as deleted_at
from
    {{ source('deel_public', 'eor_employee_file_submission') }}

{% endsnapshot %}
