{% snapshot deel_public__trusted_devices_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'trusted_devices')) }},
    cast(null as timestamptz) as deleted_at
from
    {{ source('deel_public', 'trusted_devices') }}

{% endsnapshot %}
