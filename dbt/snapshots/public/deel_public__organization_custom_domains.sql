{% snapshot deel_public__organization_custom_domains_snapshot %}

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
    {{ dbt_utils.star(source('deel_public', 'organizationcustomdomains')) }}
from
    {{ source('deel_public', 'organizationcustomdomains') }}

{% endsnapshot %}