-- base_profile_organization_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'base',
    tags = ['hourly']
) }}

with profile_org_mapping as (
    select distinct
        profile_id,
        organization_id,
        profile_type
    from {{ ref('base_profile_organization_contract_mapping') }}
),

org_roles as (
    select
        profile_id,
        organization_id,
        listagg(distinct role, ', ') as organization_role_list,
        boolor_agg(role = 'ORGANIZATION_ADMIN') as is_organization_admin
    from {{ ref('stg_deel_public__organization_profiles') }}
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['pom.profile_id','pom.organization_id','pom.profile_type']) }} as unique_key,
        pom.profile_id,
        pom.organization_id,
        pom.profile_type,
        orgr.organization_role_list,
        orgr.is_organization_admin
    from
        profile_org_mapping as pom
        left join org_roles as orgr
            on
                pom.organization_id = orgr.organization_id
                and pom.profile_id = orgr.profile_id
)

select *
from final
