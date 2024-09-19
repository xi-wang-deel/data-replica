-- fact_role_tier_summary.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "platform",
    tags = ["hourly", "product"]
) }}

with base_organization as (
    select *
    from {{ ref('base_organization') }}
),

int_team_profiles as (
    select *
    from {{ ref('int_team_profiles') }}
),

organization_profiles as (
    select *
    from {{ ref('stg_deel_public__organization_profiles') }}
),

total_organizations as (
    select
        coalesce(cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct organization_id) as total_orgs
    from base_organization
    group by 1
),

total_team_roles as (
    select
        coalesce(base_organization.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct int_team_profiles.profile_id) as total_profiles_with_team_role_per_tier
    from int_team_profiles
        left join base_organization
            on int_team_profiles.organization_id = base_organization.organization_id
    group by 1
),

total_organization_roles as (
    select
        coalesce(base_organization.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct organization_profiles.profile_id) as total_profiles_with_org_role_per_tier
    from organization_profiles
        left join base_organization
            on organization_profiles.organization_id = base_organization.organization_id
    group by 1
),

team_roles as (
    select
        int_team_profiles.role,
        'team_role' as role_type,
        coalesce(base_organization.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct int_team_profiles.organization_id) as orgs_with_role,
        count(distinct int_team_profiles.profile_id) as profiles_with_role
    from int_team_profiles
        left join base_organization
            on int_team_profiles.organization_id = base_organization.organization_id
    group by 1, 2, 3
),

organization_roles as (
    select
        organization_profiles.role,
        'org_role' as role_type,
        coalesce(base_organization.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct organization_profiles.organization_id) as orgs_with_role,
        count(distinct organization_profiles.profile_id) as profiles_with_role
    from organization_profiles
        left join base_organization
            on organization_profiles.organization_id = base_organization.organization_id
    group by 1, 2, 3
),

all_roles as (
    select *
    from team_roles

    union all

    select *
    from organization_roles
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['all_roles.role', 'all_roles.cs_customer_tier', 'all_roles.role_type']) }} as unique_key,
        all_roles.role,
        all_roles.cs_customer_tier,
        all_roles.role_type,
        all_roles.profiles_with_role,
        all_roles.orgs_with_role,
        total_organizations.total_orgs,
        total_organization_roles.total_profiles_with_org_role_per_tier,
        total_team_roles.total_profiles_with_team_role_per_tier,
        round(all_roles.orgs_with_role / total_organizations.total_orgs, 4) as percent_orgs_with_roles
    from all_roles
        inner join total_organizations
            on all_roles.cs_customer_tier = total_organizations.cs_customer_tier
        left join total_organization_roles
            on all_roles.cs_customer_tier = total_organization_roles.cs_customer_tier
        left join total_team_roles
            on all_roles.cs_customer_tier = total_team_roles.cs_customer_tier
)

select * from final
