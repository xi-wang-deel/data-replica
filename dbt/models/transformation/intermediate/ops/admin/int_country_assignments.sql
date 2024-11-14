-- int_country_assignments.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with country_assignments as (
    select *
    from {{ ref('stg_deel_public__country_assignments') }}
),

assignment_definitions as (
    select *
    from {{ ref('int_assignment_definitions') }}
),

admin_profiles as (
    select *
    from {{ ref('stg_deel_public__admin_profile') }}
),

final as (
    select
        -- IDs
        c.country_assignment_id,
        c.assignment_id,
        c.admin_profile_id,
        a.admin_team_id,
        p.user_id as assigned_user_id,

        -- Strings
        c.country_code,
        a.assignment_name as assigned_role,
        a.assignment_category as assigned_role_category,
        a.assignment_team as assigned_role_team,
        p.admin_profile_email as assigned_email,
        p.admin_profile_full_name as assigned_full_name,

        -- Numerics
        -- Booleans
        a.is_required_for_country_assignments as is_assignment_required,
        p.is_admin_profile_active as is_assigned_profile_active,
        -- Dates
        -- Timestamps
        c.created_at as country_assignment_created_at,
        c.updated_at as country_assignment_updated_at
        -- Semi-structured data

    from
        country_assignments as c

        left join admin_profiles as p
            on c.admin_profile_id = p.admin_profile_id

        left join assignment_definitions as a
            on c.assignment_id = a.assignment_id
)

select *
from final
