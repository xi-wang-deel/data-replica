{% snapshot deel_public__ba_contract_benefits_snapshot %}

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
    {{ dbt_utils.star(source('deel_public', 'ba_contract_benefits')) }},
    null as deleted_at
from
    {{ source('deel_public', 'ba_contract_benefits') }}

{% endsnapshot %}