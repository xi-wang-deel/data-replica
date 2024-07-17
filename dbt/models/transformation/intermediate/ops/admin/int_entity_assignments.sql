-- int_entity_assignments.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
) }}

with entity_assignments as (
    select *
    from {{ ref('stg_deel_public__admin_profile_entities') }}
),

legal_entities as (
    select *
    from {{ ref('stg_deel_public__legal_entities') }}
),

final as (
    select
        -- IDs
        e.entity_assignment_id,
        e.legal_entity_id,
        e.admin_profile_id,

        -- Strings
        e.entity_assignment_type,
        'PRM/PIM' as assigned_role,
        l.country_code as entity_country_code,
        l.name as entity_name,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        e.created_at as entity_assignment_created_at,
        e.updated_at as entity_assignment_updated_at
        -- Semi-structured data

    from
        entity_assignments as e

        left join legal_entities as l
            on e.legal_entity_id = l.legal_entity_id
)

select *
from final
