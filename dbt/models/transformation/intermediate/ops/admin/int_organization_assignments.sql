-- int_organization_assignments.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with organization_region_hrxes as (
    select *
    from {{ ref('stg_deel_public__organization_region_hrxes') }}
),

admin_profiles as (
    select *
    from {{ ref('stg_deel_public__admin_profile') }}
),

final as (
    select
        -- IDs
        o.organization_assignment_id,
        o.organization_id,
        o.admin_profile_id,
        p.user_id as assigned_user_id,
        {{ dbt_utils.generate_surrogate_key(['o.organization_id', 'o.assignment_area']) }} as organization_area_unique_key,

        -- Strings
        o.assignment_area,
        p.admin_profile_email as assigned_email,
        p.admin_profile_full_name as assigned_full_name,

        -- Numerics

        -- Booleans
        p.is_admin_profile_active as is_assigned_profile_active
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from
        organization_region_hrxes as o

        left join admin_profiles as p
            on o.admin_profile_id = p.admin_profile_id
)

select *
from final
