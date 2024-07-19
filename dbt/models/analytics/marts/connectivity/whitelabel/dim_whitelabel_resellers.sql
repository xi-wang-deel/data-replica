-- dim_whitelabel_resellers.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_whitelabel',
    tags = ['bi_daily']
) }}


with resellers as (

    select
        organization_id::string as organization_id,
        tag_name,
        tag_created_at
    from {{ ref('product_admin_tags') }}
    where tag_id = 499  /* returning reseller tag */

),

orgs_enabled_wl as (

    select organization_id::string as organization_id
    from {{ ref('base_organization') }}
    where is_whitelabel_enabled = true

),

combined as (

    select organization_id
    from resellers
    union  /* unioning as some orgs enabled WL do not have a reseller tag */
    select organization_id
    from orgs_enabled_wl

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['combined.organization_id', 'org.created_at']) }} as pk,
        combined.organization_id,
        org.name as organization_name,
        org.legal_entity_country_code,
        org.company_segment,
        org.company_size_segment,
        org.industry,
        org.is_whitelabel_enabled,
        org.created_at as organization_created_at,
        org.whitelabel_enabled_at

    from combined
        inner join {{ ref('base_organization') }} as org
            on combined.organization_id = org.organization_id

)

select *
from final
