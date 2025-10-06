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
    where tag_id = 499  /* returning reseller tag */

),

orgs_enabled_wl as (

    select
        organization_id,
        true as is_whitelabel_enabled,
        whitelabel_enabled_at
    from {{ ref('stg_deel_public__whitelabel_settings') }}
    where is_whitelabel_disabled = false

),

ai_settings as (

    select
        organization_id,
        is_ai_enabled,
        profile_types_ai_enabled,
        profile_types_ai_disabled,
        deel_ai_settings
    from {{ ref('int_whitelabel_ai_feature_settings') }}

),

combined as (

    select
        coalesce(resellers.organization_id, wl.organization_id) as organization_id,
        coalesce(wl.is_whitelabel_enabled, false) as is_whitelabel_enabled,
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

custom_domains as (

    select
        organization_id,
        custom_domain_url,
        custom_domain_status,
        custom_domain_request_created_at,
        custom_domain_request_updated_at
    from {{ ref('stg_deel_public__white_label_custom_domain_requests') }}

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

        combined.is_whitelabel_enabled,

        -- AI settings
        ai_settings.is_ai_enabled,
        ai_settings.profile_types_ai_enabled,
        ai_settings.profile_types_ai_disabled,
        ai_settings.deel_ai_settings,

        -- Custom domain details
        custom_domains.custom_domain_url,
        custom_domains.custom_domain_status,
        custom_domains.custom_domain_request_created_at,
        custom_domains.custom_domain_request_updated_at,

        org.created_at as organization_created_at,
        combined.whitelabel_enabled_at,
        combined.reseller_tagged_at

    from combined
        inner join {{ ref('base_organization') }} as org
            on combined.organization_id = org.organization_id
        left join ai_settings
            on combined.organization_id = ai_settings.organization_id
        left join custom_domains
            on combined.organization_id = custom_domains.organization_id

)

select *
from final
