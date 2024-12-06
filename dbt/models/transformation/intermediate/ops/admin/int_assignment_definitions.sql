-- int_assignment_definitions.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with assignment_definitions as (
    select *
    from {{ ref('stg_deel_public__admin_team_assignment_definitions') }}
),

admin_teams as (
    select *
    from {{ ref('stg_deel_public__admin_teams') }}
),

final as (
    select
        -- IDs
        a.assignment_id,
        a.admin_team_id,

        -- Strings
        a.assignment_name,
        a.assignment_category,
        t.admin_team_name as assignment_team,

        -- Numerics
        -- Booleans
        a.is_required_for_country_assignments,
        a.is_required_for_eor_entity_assignments,
        a.is_required_for_gp_entity_assignments,
        -- Dates
        -- Timestamps
        a.created_at,
        a.updated_at,

        -- Semi structured
        a.non_mandatory_countries,
        a.mandatory_countries

    from
        assignment_definitions as a

        left join admin_teams as t
            on a.admin_team_id = t.admin_team_id
)

select *
from final
