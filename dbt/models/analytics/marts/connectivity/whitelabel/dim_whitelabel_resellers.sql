-- dim_whitelabel_resellers.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}


with resellers as (

    select
        organization_id::string as organization_id,
        tag_name,
        tag_created_at as reseller_tagged_at
    from {{ ref('product_admin_tags') }}
    where
        tag_id = 499  /* returning reseller tag */
        and organization_id != '40379' /* excluding whitelabel QA org */

),

orgs_enabled_wl as (

    select
        organization_id::string as organization_id,
        whitelabel_enabled_at
    from {{ ref('base_organization') }}
    where
        is_whitelabel_enabled = true
        and organization_id != '40379' /* excluding whitelabel QA org */

),

combined as (

    select
        coalesce(resellers.organization_id, wl.organization_id) as organization_id,
        case
            when resellers.organization_id is not null and wl.organization_id is not null then 'white-label reseller'
            when resellers.organization_id is not null then 'reseller only'
            when wl.organization_id is not null then 'white-label only'
        end as client_category,
        resellers.reseller_tagged_at,
        wl.whitelabel_enabled_at
    from resellers
        full outer join orgs_enabled_wl as wl
            on resellers.organization_id = wl.organization_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['combined.organization_id', 'org.created_at']) }} as pk,
        combined.organization_id,
        org.name as organization_name,
        combined.client_category,
        org.legal_entity_country_code,
        org.company_segment,
        org.company_size_segment,
        org.industry,
        org.is_whitelabel_enabled,
        org.created_at as organization_created_at,
        combined.whitelabel_enabled_at,
        combined.reseller_tagged_at

    from combined
        inner join {{ ref('base_organization') }} as org
            on combined.organization_id = org.organization_id

)

select *
from final
