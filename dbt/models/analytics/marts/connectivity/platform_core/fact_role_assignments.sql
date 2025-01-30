-- fact_role_assignments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['bi_daily']
) }}

with role_assignments as (

    select *
    from {{ ref('int_role_assignments') }}

),

custom_roles as (

    select
        role_id,
        profile_id,
        team_id
    from {{ ref('int_custom_roles') }}
    where event_type = 'custom_role_assigned'

),

team_roles_aggregated as (

    select
        profile_id,
        array_agg(distinct role_name) within group (order by role_name) as team_roles,
        array_size(array_agg(distinct role_name) within group (order by role_name)) as count_unique_team_roles
    from role_assignments
    where role_scope = 'team'
    group by 1

),

final as (

    select
        role_assignments.unique_key,
        role_assignments.role_id,
        role_assignments.profile_id,
        role_assignments.organization_id,
        role_assignments.team_id,
        role_assignments.legal_entity_id,
        role_assignments.profile_type,
        role_assignments.role_name,
        role_assignments.role_type,
        role_assignments.role_scope,
        role_assignments.role_description,
        role_assignments.is_profile_org_admin,
        iff(custom_roles.role_id is not null, true, false) as is_custom_role,
        team_roles_aggregated.count_unique_team_roles,
        team_roles_aggregated.team_roles,
        role_assignments.permission_sets,
        role_assignments.role_created_at,
        role_assignments.role_assigned_at
    from role_assignments
        left join custom_roles
            on
                role_assignments.profile_id = custom_roles.profile_id
                and role_assignments.team_id = custom_roles.team_id
        left join team_roles_aggregated
            on role_assignments.profile_id = team_roles_aggregated.profile_id

)

select *
from final
