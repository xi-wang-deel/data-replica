{% snapshot users_snapshot %} -- noqa: PRS

-- this snapshot is a test to see if performance is good while checking all columns

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'users')) }}
from
    {{ source('deel_public', 'users') }}

{% endsnapshot %}
