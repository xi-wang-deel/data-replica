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
        contractid as contract_id,
        customfieldid as custom_field_id,
        value,
        oldcustomfieldid as old_custom_field_id,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,
        null as _fivetran_id,
        "_meta/op" = 'd' as _fivetran_deleted,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'contractcustomfields') }}
      where "_meta/op" != 'd'
  )

select *
from final
