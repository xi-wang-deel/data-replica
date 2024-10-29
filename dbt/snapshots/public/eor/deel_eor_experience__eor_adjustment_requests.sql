{% snapshot deel_eor_experience__eor_adjustment_requests_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_eor_experience',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = False
  )
}}

select
    {{ dbt_utils.star(source('deel_eor_experience', 'adjustmentrequest')) }}
from
    {{ source('deel_eor_experience', 'adjustmentrequest') }}

{% endsnapshot %}
