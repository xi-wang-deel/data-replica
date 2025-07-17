-- tmp_marketing_campaigns

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["bi_daily"]
) }}

with final as (
    select
        -- IDs
        unique_key,
        campaign_id,

        -- Strings
        funnel_stage,
        marketing_program,
        marketing_team,
        utm_source,
        traffic_source_group,
        campaign_name,
        campaign_join_key,
        campaign_group,
        campaign_type,
        campaign_details,
        campaign_category,
        campaign_category_marketing_group,
        campaign_region_tier,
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
        abm_campaign_program_type,
        marketing_program_source,
        paid_ads_okr_region_group,
        paid_ads_okr_channel_group,

        -- Booleans
        is_searchbrand_type,
        is_abm_campaign,
        has_utm_content,
        is_evergreen_campaign,
        is_paid_program,

        -- Timestamps
        created_at

    from {{ ref('int_tmp_marketing_campaigns') }}
)

select * from final
