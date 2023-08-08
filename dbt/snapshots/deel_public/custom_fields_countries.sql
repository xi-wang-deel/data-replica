{% snapshot deel_public__custom_fields_countries_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

select
    {{ dbt_utils.star(source('deel_public', 'custom_fields_countries')) }},
    null as deleted_at
from
    {{ source('deel_public', 'custom_fields_countries') }}

{% endsnapshot %}
