-- dim_organization_custom_domains.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}


with custom_domains as (

    select
        custom_domain_id,
        organization_id,
        custom_domain_name,
        login_type,
        is_logo_added,
        is_color_added,
        is_custom_domain_added,
        is_setup_completed,
        custom_domain_created_at,
        custom_domain_updated_at,
        setup_completed_at

    from {{ ref('stg_deel_public__organization_custom_domains') }}
    where is_most_recent_version = true

),

whitelabel_orgs as (

    select organization_id::string as organization_id
    from {{ ref('base_organization') }}
    where is_whitelabel_enabled = true

),

final as (

    select
        custom_domains.custom_domain_id,
        custom_domains.organization_id,
        custom_domains.custom_domain_name,
        custom_domains.login_type,
        custom_domains.is_logo_added,
        custom_domains.is_color_added,
        custom_domains.is_custom_domain_added,
        custom_domains.is_setup_completed,
        iff(whitelabel_orgs.organization_id is not null, true, false) as is_whitelabel_org,
        custom_domains.custom_domain_created_at,
        custom_domains.custom_domain_updated_at,
        custom_domains.setup_completed_at

    from custom_domains
        left join whitelabel_orgs
            on custom_domains.organization_id = whitelabel_orgs.organization_id

)

select *
from final
