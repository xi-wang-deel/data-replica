{% snapshot deel_mobility__visa_applications_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_mobility',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_mobility', 'visa_applications')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_mobility', 'visa_applications') }}

{% endsnapshot %}
