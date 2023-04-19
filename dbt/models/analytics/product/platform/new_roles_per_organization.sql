{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with team_profile_roles as (
select distinct
    organization_id,
    role as team_role
from {{ ref('dim_team_profiles') }}
    where organization_id is not null
),

org_roles as (
select distinct
    organization_id,
    role as org_role
from {{ ref('dim_organization_profiles') }}
    where organization_id is not null
),

new_or_old_role_per_org as (
select
    coalesce(orr.organization_id, pr.organization_id) as organization_id,
    orr.org_role,
    pr.team_role,
    case when (pr.team_role in ('CONTROLLER', 'SUPPORT', 'ADMIN', 'NORMAL', 'SALES') or pr.team_role is null) then 'old_role' else 'new_role' end as team_role_groups,
    case when (orr.org_role in ('ORGANIZATION_ADMIN', 'MANAGER', 'NORMAL') or orr.org_role is null) then 'old_role' else 'new_role' end as org_role_groups,
    case when team_role_groups = 'new_role' or org_role_groups = 'new_role' then 'new_role' else 'old_role' end as role_group_per_org
from org_roles orr
full outer join team_profile_roles pr
    on pr.organization_id = orr.organization_id
order by 1
),

grouping_per_org as (
select distinct
    organization_id,
    role_group_per_org
from new_or_old_role_per_org
),

final_roles_per_org as (
select
    organization_id,
    max(case when role_group_per_org = 'new_role' then 1 else 0 end) as has_new_role,
    max(case when role_group_per_org = 'old_role' then 1 else 0 end) as has_old_role
from grouping_per_org
group by 1
order by 1
)

select
    dor.organization_id,
    case
        when
            (lower(dor.name) like ('%deel%')
                 or lower(dor.legal_company_name) like ('%deel%')
                 or lower(dor.legal_company_name_clean) like ('%deel%')
                 or lower(dor.account_name) like ('%deel%'))
            and lower(dor.legal_company_name_clean) not like ('%test%')
        then 'yes'
    end as is_deel_org,
    fro.has_new_role,
    fro.has_old_role
from {{ ref('dim_organization') }} dor
left join final_roles_per_org fro
    on fro.organization_id = dor.organization_id
order by 1