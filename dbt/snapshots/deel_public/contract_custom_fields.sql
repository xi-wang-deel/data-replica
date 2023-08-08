{% snapshot deel_public__contract_custom_fields_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = "customfieldid || ' - ' || contractid || ' - ' || coalesce(deletedat, '2999-12-31')",
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_public', 'contractcustomfields')) }},
    null as deleted_at
from
    {{ source('deel_public', 'contractcustomfields') }}

{% endsnapshot %}
