{% snapshot deel_public__termination_reasons_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- disabling this snapshot. Never used

select
    {{ dbt_utils.star(source('deel_public', 'termination_reasons')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_public', 'termination_reasons') }}

{% endsnapshot %}
