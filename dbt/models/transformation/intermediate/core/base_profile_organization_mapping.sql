-- base_profile_organization_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'core',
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

org_poc as (
    select
        pocs.profile_id,
        pocs.organization_id,
        listagg(distinct pocs.poc_type, '; ') as poc_type_list, -- semicolon-delimited format is relevant for Gainsight to ingest properly from external sources 
        listagg(distinct concat(pocs.poc_type, '_', pocs.poc_region), '; ') as poc_region_list, --  add the type for differentiation between regions 
        listagg(distinct concat(pocs.poc_type, '_', pocs.poc_notes), '; ') as poc_notes_list,  --  add the type for differentiation between notes 
        array_to_string(array_agg(flat_elem.product), '; ') as poc_products_list, --  add the type for differentiation between products
        max(pocs.poc_level) as poc_level -- keep the max seniority level in case there are multiple entries per profile
    from {{ ref('stg_deel_public__organization_main_pocs') }} as pocs,
        lateral flatten(input => pocs.products, outer => true) as f,
        lateral (
            select f.value::string as product
        ) as flat_elem
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['pom.profile_id','pom.organization_id','pom.profile_type']) }} as unique_key,
        pom.profile_id,
        pom.organization_id,
        pom.profile_type,
        orgr.organization_role_list,
        orgr.is_organization_admin,
        org_poc.poc_type_list,
        org_poc.poc_region_list,
        org_poc.poc_notes_list,
        org_poc.poc_products_list,
        org_poc.poc_level
    from
        profile_org_mapping as pom
        left join org_roles as orgr
            on
                pom.organization_id = orgr.organization_id
                and pom.profile_id = orgr.profile_id
        left join org_poc
            on
                pom.organization_id = org_poc.organization_id
                and pom.profile_id = org_poc.profile_id
)

select *
from final
