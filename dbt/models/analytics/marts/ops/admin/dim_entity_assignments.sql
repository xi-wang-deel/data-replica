-- dim_entity_assignments

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['daily']
) }}

with entity_assignments as (
    select *
    from {{ ref('int_entity_assignments') }}
),

admin_profiles as (
    select *
    from {{ ref('stg_deel_public__admin_profile') }}
),

payroll_country_assignments as (
    select distinct
        country_code,
        admin_profile_id,
        true as is_assigned_payroll
    from {{ ref('int_country_assignments') }}

    where assigned_role_category = 'payroll'
),

final as (
    select
        -- IDs
        e.entity_assignment_id,
        e.legal_entity_id,
        e.admin_profile_id,
        e.assignment_id,
        p.user_id as assigned_user_id,
        p.admin_profile_email as assigned_email,
        p.admin_profile_full_name as assigned_full_name,

        -- Strings
        e.entity_assignment_type,
        e.assigned_role,
        e.assigned_role_category,
        e.entity_country_code,
        e.entity_name,

        -- Numerics
        -- Booleans
        p.is_admin_profile_active as is_assigned_profile_active,
        coalesce(c.is_assigned_payroll, false) as is_assigned_country_payroll_role,
        -- Dates
        -- Timestamps
        e.entity_assignment_created_at,
        e.entity_assignment_updated_at
        -- Semi-structured data

    from
        entity_assignments as e

        left join admin_profiles as p
            on e.admin_profile_id = p.admin_profile_id

        left join payroll_country_assignments as c
            on
                e.entity_country_code = c.country_code
                and e.admin_profile_id = c.admin_profile_id
)

select *
from final
