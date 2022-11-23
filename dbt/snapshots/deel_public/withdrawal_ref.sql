{% snapshot deel_public__withdrawal_ref_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'withdrawal')) }},
    null as deleted_at
from
    {{ source('deel_public', 'withdrawal') }}

{% endsnapshot %}
