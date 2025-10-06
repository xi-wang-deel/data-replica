-- fact_entity_assignments_activity

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['daily']
) }}

with entity_assignments as (
    select *
    from {{ ref('int_entity_assignments_activity') }}
),

final as (
    select

        -- Primary key
        e.pk,

        -- IDs
        e.entity_assignment_id,
        e.legal_entity_id,
        e.admin_profile_id,
        e.assignment_id,
        e.assigned_user_id,
        e.assigned_email,
        e.assigned_full_name,
        e.entity_role_profile_unique_key,

        -- Strings
        e.entity_assignment_type,
        e.assigned_role,
        e.assigned_role_category,
        e.assigned_role_team,
        e.entity_country_code,
        e.entity_name,

        -- Numerics

        -- Booleans
        e.is_assigned_profile_active,
        e.is_current_state,

        -- Dates
        e.calendar_activity_date,

        -- Timestamps
        e.entity_assignment_created_at,
        e.entity_assignment_updated_at

        -- Semi-structured data

    from
        entity_assignments as e
)

select *
from final
