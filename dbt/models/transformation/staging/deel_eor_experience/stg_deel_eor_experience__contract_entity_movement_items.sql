-- stg_deel_eor_experience__contract_entity_movements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (

    select
        -- IDs
        id as contract_entity_movement_item_id,
        contracts_entity_movement_id as contract_entity_movement_id,
        eor_contract_id,
        origin_legal_entity_id,
        destination_legal_entity_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    -- Semi-structured data

    from {{ source('deel_eor_experience_stream', 'contracts_entity_movement_item') }}
    where "_meta/op" != 'd'

)

select *
from final
