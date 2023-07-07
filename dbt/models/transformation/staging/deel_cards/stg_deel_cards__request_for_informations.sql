-- stg_deel_cards__request_for_informations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as card_rfi_id,
        userid as card_user_id,
        externalid as external_id,
        externalservice as external_service,
        type,
        description,
        remarks,
        mandatory as is_mandatory,
        provided as is_provided,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('deel_cards', 'requestforinformations') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
