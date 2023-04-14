{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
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
from {{ active_snapshot('deel_public__contract_custom_fields_snapshot') }}
