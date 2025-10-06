-- stg_deel_employment__third_parties_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as third_party_setting_id,
        third_party_id,
        legal_entity_id,


        -- Strings
        default_payer,
        remittance_cadence,
        remittance_cadence_description,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'third_parties_settings') }}
    where
        "_meta/op" != 'd'
)

select *
from final
