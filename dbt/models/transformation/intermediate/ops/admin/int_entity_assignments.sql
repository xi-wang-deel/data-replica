-- int_entity_assignments.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with entity_assignments as (
    select *
    from {{ ref('stg_deel_public__admin_profile_entities') }}
),

legal_entities as (
    select *
    from {{ ref('stg_deel_public__legal_entities') }}
),

assignment_definitions as (
    select *
    from {{ ref('int_assignment_definitions') }}
),

final as (
    select
        -- IDs
        e.entity_assignment_id,
        e.legal_entity_id,
        e.admin_profile_id,
        e.assignment_id,

        -- Strings
        e.entity_assignment_type,
        a.assignment_name as assigned_role,
        a.assignment_category as assigned_role_category,
        a.assignment_team as assigned_role_team,
        l.country_code as entity_country_code,
        l.name as entity_name,

        -- Numerics
        -- Booleans
        case
            when e.entity_assignment_type = 'EOR' then a.is_required_for_eor_entity_assignments
            when e.entity_assignment_type = 'GP' then a.is_required_for_gp_entity_assignments
            else false
        end as is_assignment_required,
        -- Dates
        -- Timestamps
        e.created_at as entity_assignment_created_at,
        e.updated_at as entity_assignment_updated_at
        -- Semi-structured data

    from
        entity_assignments as e

        left join legal_entities as l
            on e.legal_entity_id = l.legal_entity_id

        left join assignment_definitions as a
            on e.assignment_id = a.assignment_id
)

select *
from final
