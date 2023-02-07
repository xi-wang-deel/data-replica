{% snapshot deel_public__invites_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'invites')) }}
from
    {{ source('deel_public', 'invites') }}

{% endsnapshot %}
