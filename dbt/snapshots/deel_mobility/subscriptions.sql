{% snapshot deel_mobility__subscriptions_snapshot %}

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
    {{ dbt_utils.star(source('deel_mobility', 'subscriptions')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_mobility', 'subscriptions') }}

{% endsnapshot %}
