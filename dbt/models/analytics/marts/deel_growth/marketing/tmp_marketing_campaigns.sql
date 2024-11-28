-- tmp_marketing_campaigns

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key([
                            'campaign_join_key',
                            'utm_source',
                            'marketing_program'
                            ]
        ) }} as unique_key,
        campaign_id,

        -- Strings
        funnel_stage,
        marketing_program,
        marketing_team,
        utm_source,
        campaign_name,
        campaign_join_key,
        campaign_group,
        campaign_type,
        campaign_details,
        campaign_category,
        business_unit,
        primary_product_code,
        vendor,
        ad_type,
        geo_info,
        region,
        tier,
        country_code,
        deel_region,
        audience,
        targeting,
        other_details,
        segment,

        -- Booleans
        is_searchbrand_type,
        is_abm_campaign,
        has_utm_content,

        -- Timestamps
        min(created_at)   as created_at,
        max(last_seen_at) as last_seen_at
    from {{ ref('int_marketing_campaigns') }}
    group by all
)

select * from final
