-- fact_country_assignments_activity

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['daily']
) }}

with country_assignments_activity as (
    select *
    from {{ ref('int_country_assignments_activity') }}
),

final as (
    select

        -- Primary key
        a.pk,

        -- IDs
        a.country_assignment_id,
        a.assignment_id,
        a.admin_profile_id,
        a.admin_team_id,
        a.assigned_user_id,
        a.country_role_profile_unique_key,

        -- Strings
        a.country_code,
        a.assigned_role,
        a.assigned_role_category,
        a.assigned_role_team,
        a.assigned_email,
        a.assigned_full_name,

        -- Numerics

        -- Booleans
        a.is_assignment_required,
        a.is_assigned_profile_active,
        a.is_current_state,

        -- Dates
        a.calendar_activity_date,


        -- Timestamps
        a.country_assignment_created_at,
        a.country_assignment_updated_at

        -- Semi-structured data

    from
        country_assignments_activity as a
)

select *
from final
