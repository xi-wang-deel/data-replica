{% snapshot deel_mobility__visa_immigration_assessments_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_mobility',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_mobility', 'visa_immigration_assessments')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_mobility', 'visa_immigration_assessments') }}

{% endsnapshot %}
