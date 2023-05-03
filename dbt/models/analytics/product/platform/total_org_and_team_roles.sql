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

team_roles as (
    select
        dtp.role,
        'team_role' as role_type,
        coalesce(dor.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct dtp.organization_id) as orgs_with_role,
        count(distinct dtp.profile_id) as profiles_with_role
    from {{ ref('dim_team_profiles') }} dtp
    left join {{ ref('dim_organization') }} dor on dor.organization_id = dtp.organization_id
    group by 1,2,3
),

organization_roles as (
    select
        dop.role,
        'org_role' as role_type,
        coalesce(dor.cs_customer_tier, 'no tier') as cs_customer_tier,
        count(distinct dop.organization_id) as orgs_with_role,
        count(distinct dop.profile_id) as profiles_with_role
    from {{ ref('dim_organization_profiles') }} dop
    left join {{ ref('dim_organization') }} dor on dor.organization_id = dop.organization_id
    group by 1,2,3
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
    round(ar.orgs_with_role / tor.total_orgs,4) as percent_orgs_with_roles
from all_roles ar
join total_orgs tor on tor.cs_customer_tier = ar.cs_customer_tier
order by 2,3 desc