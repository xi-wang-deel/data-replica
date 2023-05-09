-- stg_deel_public__contract_custom_fields.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.surrogate_key(['contractid', 'customfieldid', 'oldcustomfieldid']) }} as contract_custom_field_id,
        contractid as contract_id,
        customfieldid as custom_field_id,
        value,
        oldcustomfieldid as old_custom_field_id,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'contractcustomfields') }}
    where _fivetran_deleted = false
)

select *
from final
