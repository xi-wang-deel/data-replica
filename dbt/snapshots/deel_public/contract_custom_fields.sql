{% snapshot deel_public__contract_custom_fields_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = "customfieldid || ' - ' || contractid || ' - ' || deletedat",
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public', 'contractcustomfields')) }},
    null as deleted_at
from
    {{ source('deel_public', 'contractcustomfields') }}

{% endsnapshot %}