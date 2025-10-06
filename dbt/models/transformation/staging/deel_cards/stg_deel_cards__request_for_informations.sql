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
        -- IDs
        id as card_rfi_id,
        userid as card_user_id,
        externalid as external_id,

        -- Strings
        externalservice as external_service,
        type,
        description,
        remarks,

        -- Numerics

        -- Booleans
        mandatory as is_mandatory,
        provided as is_provided,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from
        {{ source('deel_cards_stream', 'requestforinformations') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
