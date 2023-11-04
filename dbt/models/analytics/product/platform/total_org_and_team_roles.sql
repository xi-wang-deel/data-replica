{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with total_orgs as (
    select
        coalesce(cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct organization_id) as total_orgs
    from {{ ref('dim_organization') }}
    group by 1
),

total_team_roles as (
    select
        coalesce(dor.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct dtp.profile_id) as total_profiles_with_team_role_per_tier
    from {{ ref('dim_team_profiles') }} as dtp
        left join {{ ref('dim_organization') }} as dor on dtp.organization_id = dor.organization_id
    group by 1
    order by 1
),

total_org_roles as (
    select
        coalesce(dor.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct dop.profile_id) as total_profiles_with_org_role_per_tier
    from {{ ref('dim_organization_profiles') }} as dop
        left join {{ ref('dim_organization') }} as dor on dop.organization_id = dor.organization_id
    group by 1
    order by 1
),

team_roles as (
    select
        dtp.role,
        'team_role' as role_type,
        coalesce(dor.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct dtp.organization_id) as orgs_with_role,
        count(distinct dtp.profile_id) as profiles_with_role
    from {{ ref('dim_team_profiles') }} as dtp
        left join {{ ref('dim_organization') }} as dor on dtp.organization_id = dor.organization_id
    group by 1, 2, 3
),

organization_roles as (
    select
        dop.role,
        'org_role' as role_type,
        coalesce(dor.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct dop.organization_id) as orgs_with_role,
        count(distinct dop.profile_id) as profiles_with_role
    from {{ ref('dim_organization_profiles') }} as dop
        left join {{ ref('dim_organization') }} as dor on dop.organization_id = dor.organization_id
    group by 1, 2, 3
),

all_roles as (
    select *
    from team_roles

    union all

    select *
    from organization_roles
)

select
    ar.role,
    ar.cs_customer_tier,
    ar.role_type,
    ar.profiles_with_role,
    ar.orgs_with_role,
    tor.total_orgs,
    tors.total_profiles_with_org_role_per_tier,
    ttr.total_profiles_with_team_role_per_tier,
    round(ar.orgs_with_role / tor.total_orgs, 4) as percent_orgs_with_roles
from all_roles as ar
    inner join total_orgs as tor on ar.cs_customer_tier = tor.cs_customer_tier
    left join total_org_roles as tors on ar.cs_customer_tier = tors.cs_customer_tier
    left join total_team_roles as ttr on ar.cs_customer_tier = ttr.cs_customer_tier
order by 2, 3 desc
