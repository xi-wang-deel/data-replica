{% snapshot deel_public__profile_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}


select
    {{ dbt_utils.star(source('deel_public', 'profile')) }},
    null as deleted_at
from
    {{ source('deel_public', 'profile') }}
where 1 = 2 -- Todo: remove filter to enable snapshot

{% endsnapshot %}
