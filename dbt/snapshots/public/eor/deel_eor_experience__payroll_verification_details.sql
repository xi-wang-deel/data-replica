{% snapshot deel_eor_experience__payroll_verification_details_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_eor_experience',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_eor_experience', 'payroll_verification_details')) }}
from
    {{ source('deel_eor_experience', 'payroll_verification_details') }}

{% endsnapshot %}
