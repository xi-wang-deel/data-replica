{% snapshot deel_mobility__profiles_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_mobility',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_mobility', 'profiles')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_mobility', 'profiles') }}

{% endsnapshot %}
