-- dim_organization_role_classification.sql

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
    from {{ ref('int_team_profiles') }}
    where organization_id is not null
),

org_roles as (
    select distinct
        organization_profile_id as organization_id,
        role as organization_role
    from {{ ref('stg_deel_public__organization_profiles') }}
    where organization_id is not null
),

new_or_old_role_per_org as (
    select
        coalesce(orr.organization_id, pr.organization_id) as organization_id,
        orr.organization_role,
        pr.team_role,
        case
            when (pr.team_role in ('CONTROLLER', 'SUPPORT', 'ADMIN', 'NORMAL', 'SALES') or pr.team_role is null) then 'old_role' else 'new_role'
        end as team_role_groups,
        case
            when (orr.organization_role in ('ORGANIZATION_ADMIN', 'MANAGER', 'NORMAL') or orr.organization_role is null) then 'old_role' else
                'new_role'
        end as org_role_groups,
        case when team_role_groups = 'new_role' or org_role_groups = 'new_role' then 'new_role' else 'old_role' end as role_group_per_org
    from org_roles as orr
        full outer join team_profile_roles as pr
            on orr.organization_id = pr.organization_id
),

final_roles_per_org as (
    select
        organization_id,
        max(coalesce(role_group_per_org = 'new_role', false)) as has_new_role,
        max(coalesce(role_group_per_org = 'old_role', false)) as has_old_role
    from new_or_old_role_per_org
    group by 1
),

final as (
    select
        dor.organization_id,
        coalesce(
            (
                lower(dor.name) like '%deel%'
                or lower(dor.legal_company_name) like '%deel%'
                or lower(dor.legal_company_name_clean) like '%deel%'
                or lower(dor.account_name) like '%deel%'
            )
            and lower(dor.legal_company_name_clean) not like '%test%', false
        ) as is_deel_organization,
        fro.has_new_role,
        fro.has_old_role
    from {{ ref('base_organization') }} as dor
        left join final_roles_per_org as fro
            on dor.organization_id = fro.organization_id
)

select * from final
