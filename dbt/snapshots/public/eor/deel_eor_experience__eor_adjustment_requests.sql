{% snapshot deel_eor_experience__eor_adjustment_requests_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_eor_experience',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_eor_experience', 'adjustmentrequest')) }},
    null as deleted_at
from
    {{ source('deel_eor_experience', 'adjustmentrequest') }}

{% endsnapshot %}