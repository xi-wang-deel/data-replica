-- int_role_assignments.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['bi_daily']
) }}

with roles as (

    select
        role_id,
        organization_id,
        role_name,
        lower(role_type) as role_type,
        lower(role_scope) as role_scope,
        role_description,
        permission_sets,
        role_created_at
    from {{ ref('stg_deel_public__roles') }}

),

teams as (

    select
        team_id,
        organization_id
    from {{ ref('stg_deel_public__teams') }}

),

organization_roles as (

    select
        organization_profiles.role_id,
        organization_profiles.profile_id,
        organization_profiles.organization_id,
        null as team_id,
        null as legal_entity_id,
        roles.role_name,
        roles.role_type,
        roles.role_scope,
        roles.role_description,
        roles.permission_sets,
        roles.role_created_at,
        organization_profiles.created_at as role_assigned_at
    from {{ ref('stg_deel_public__organization_profiles') }} as organization_profiles --noqa
        inner join roles
            on organization_profiles.role_id = roles.role_id

),

team_roles as (

    select
        team_profiles.role_id,
        team_profiles.profile_id,
        teams.organization_id,
        team_profiles.team_id,
        null as legal_entity_id,
        roles.role_name,
        roles.role_type,
        roles.role_scope,
        roles.role_description,
        roles.permission_sets,
        roles.role_created_at,
        roles.role_created_at as role_assigned_at -- proxy
    from {{ ref('stg_deel_public__team_profiles') }} as team_profiles
        inner join roles
            on team_profiles.role_id = roles.role_id
        inner join teams
            on team_profiles.team_id = teams.team_id

),

entity_roles as (

    select
        entity_profiles.role_id,
        entity_profiles.profile_id,
        roles.organization_id,
        null as team_id,
        entity_profiles.legal_entity_id,
        roles.role_name,
        roles.role_type,
        roles.role_scope,
        roles.role_description,
        roles.permission_sets,
        roles.role_created_at,
        entity_profiles.created_at as role_assigned_at
    from {{ ref('stg_deel_public__legal_entity_profiles') }} as entity_profiles
        inner join roles
            on entity_profiles.role_id = roles.role_id

),

profiles as (

    select
        profile_id,
        user_id,
        profile_type,
        name,
        email
    from {{ ref('stg_deel_public__profile') }}

),

org_admin_profiles as (

    select distinct
        profile_id,
        true as is_org_admin
    from organization_roles
    where role_name = 'Organization Admin'

),

unioned as (

    select * from organization_roles
    union all
    select * from team_roles
    union all
    select * from entity_roles

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['unioned.role_id', 'unioned.profile_id', 'unioned.team_id',
            'unioned.organization_id', 'unioned.legal_entity_id']) }} as unique_key,
        unioned.role_id,
        unioned.profile_id,
        unioned.team_id,
        unioned.organization_id,
        unioned.legal_entity_id,
        profiles.profile_type,
        unioned.role_name,
        unioned.role_type,
        unioned.role_scope,
        unioned.role_description,
        coalesce(org_admin_profiles.is_org_admin, false) as is_profile_org_admin,
        unioned.permission_sets,
        unioned.role_created_at,
        unioned.role_assigned_at
    from unioned
        left join profiles
            on unioned.profile_id = profiles.profile_id
        left join org_admin_profiles
            on unioned.profile_id = org_admin_profiles.profile_id

)

select *
from final
