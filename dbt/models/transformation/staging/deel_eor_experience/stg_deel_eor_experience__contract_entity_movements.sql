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
        id as contract_entity_movement_id,
        organization_id,
        requester_profile_id,
        destination_legal_entity_id,
        entity_agreement_template_instance_id,

        -- Strings
        status,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        completed_at::timestamp_tz as completed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    -- Semi-structured data

    from {{ source('deel_eor_experience_stream', 'contracts_entity_movement') }}
    where "_meta/op" != 'd'

)

select *
from final
