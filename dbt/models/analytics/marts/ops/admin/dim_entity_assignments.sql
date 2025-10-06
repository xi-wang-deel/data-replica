-- dim_entity_assignments

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
) }}

with entity_assignments as (
    select *
    from {{ ref('int_entity_assignments_activity') }}
    where
        is_current_state = true
),

contracts as (
    select
        payroll_legal_entity_id,
        count_if(is_active_now = true) as active_contracts,
        count_if(status in ('onboarding', 'onboarded', 'in_progress')) as active_or_onboarding_contracts

    from {{ ref('int_contracts') }}

    group by 1
),

final as (
    select
        -- IDs
        e.entity_assignment_id,
        e.legal_entity_id,
        e.admin_profile_id,
        e.assignment_id,
        e.assigned_user_id,
        e.assigned_email,
        e.assigned_full_name,

        -- Strings
        e.entity_assignment_type,
        e.assigned_role,
        e.assigned_role_category,
        e.assigned_role_team,
        e.entity_country_code,
        e.entity_name,

        -- Numerics
        coalesce(c.active_contracts, 0) as active_contracts,
        coalesce(c.active_or_onboarding_contracts, 0) as active_or_onboarding_contracts,

        -- Booleans
        e.is_assigned_profile_active,
        -- Dates
        -- Timestamps
        e.entity_assignment_created_at,
        e.entity_assignment_updated_at
        -- Semi-structured data

    from
        entity_assignments as e

        left join contracts as c
            on e.legal_entity_id = c.payroll_legal_entity_id
)

select *
from final
