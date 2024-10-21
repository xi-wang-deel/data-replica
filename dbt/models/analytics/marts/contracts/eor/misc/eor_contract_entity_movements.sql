-- eor_contract_entity_movements.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with legal_entities as (
    select
        legal_entity_id,
        name,
        legal_entity_country
    from {{ ref('stg_deel_public__legal_entities') }}
),

final as (
    select
        -- IDs
        m.contract_entity_movement_item_id,
        m.contract_entity_movement_id,
        m.eor_contract_id,
        m.origin_legal_entity_id,
        m.destination_legal_entity_id,
        m.organization_id,
        m.requester_profile_id,
        m.entity_agreement_template_instance_id,

        -- Strings
        m.contract_entity_movement_status,
        p.name as requester_name,
        p.email as requester_email,
        orig_le.name as origin_legal_entity_name,
        dest_le.name as destination_legal_entity_name,
        orig_le.legal_entity_country as origin_legal_entity_country,
        dest_le.legal_entity_country as destination_legal_entity_country,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        m.completed_at,
        m.created_at,
        m.updated_at
        -- Semi-structured data

    from
        {{ ref('int_eor_contract_entity_movements') }} as m

        left join {{ ref('int_profile') }} as p
            on m.requester_profile_id = p.profile_id

        left join legal_entities as orig_le
            on m.origin_legal_entity_id = orig_le.legal_entity_id

        left join legal_entities as dest_le
            on m.destination_legal_entity_id = dest_le.legal_entity_id

)

select *
from final
