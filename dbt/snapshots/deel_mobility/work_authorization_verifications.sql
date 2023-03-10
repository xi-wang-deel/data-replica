{% snapshot deel_mobility__work_authorization_verifications_snapshot %}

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
    {{ dbt_utils.star(source('deel_mobility', 'work_authorization_verifications')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_mobility', 'work_authorization_verifications') }}

{% endsnapshot %}
