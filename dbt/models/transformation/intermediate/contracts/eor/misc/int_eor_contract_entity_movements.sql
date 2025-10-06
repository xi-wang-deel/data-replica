-- int_eor_contract_entity_movements.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        items.contract_entity_movement_item_id,
        items.contract_entity_movement_id,
        items.eor_contract_id,
        items.origin_legal_entity_id,
        items.destination_legal_entity_id,
        movements.organization_id,
        movements.requester_profile_id,
        movements.entity_agreement_template_instance_id,

        -- Strings
        movements.status as contract_entity_movement_status,

        -- Numerics
        -- Booleans

        -- Dates
        -- Timestamps
        movements.completed_at,
        items.created_at,
        items.updated_at
        -- Semi-structured data

    from
        {{ ref('stg_deel_eor_experience__contract_entity_movement_items') }} as items

        left join {{ ref('stg_deel_eor_experience__contract_entity_movements') }} as movements
            on items.contract_entity_movement_id = movements.contract_entity_movement_id
)

select *
from final
