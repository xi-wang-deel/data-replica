-- marketing_ads

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with final as (
    select
        -- IDs
        unique_key,
        campaign_id,

        -- Strings
        ad_name,
        marketing_program,
        marketing_team,
        utm_source,
        campaign_name,
        campaign_join_key,
        ad_stage,
        ad_category,
        ad_type,
        ad_details,
        ad_language,
        ad_creative_name,
        ad_other_details,
        ad_other_details2,
        ad_primary_product_code,
        ad_business_unit,
        consider_content_type,

        -- Timestamps
        created_at,
        last_seen_at
    from {{ ref('int_marketing_ads') }}
)

select * from final