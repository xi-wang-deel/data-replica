-- paid_search_keywords

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"],
    enabled = False
) }}

with paid_search_keywords_platform_stats as (
    select * from {{ ref('int_paid_search_keywords') }}
),

paid_search_conversions as (
    select * from {{ ref('int_paid_marketing_paid_search_conversions') }}
),

keyword_product_category_mapping as (
    select * from {{ ref('stg_google_sheets_deel__search_keywords_product_code_mapping') }}
),

paid_search_platform_stats_and_conversions as (
    select
        coalesce(paid_search_keywords_platform_stats.date_campaign_keyword, paid_search_conversions.date_campaign_keyword) as date_campaign_keyword,
        coalesce(paid_search_keywords_platform_stats.traffic_date, paid_search_conversions.touched_date) as traffic_date,
        coalesce(paid_search_keywords_platform_stats.utm_medium, paid_search_conversions.utm_medium) as utm_medium,
        coalesce(paid_search_keywords_platform_stats.utm_source, paid_search_conversions.utm_source) as utm_source,
        coalesce(cast(
            paid_search_conversions.utm_campaign as varchar
        ),
        cast(paid_search_keywords_platform_stats.campaign_id as varchar)) as utm_campaign,
        coalesce(paid_search_keywords_platform_stats.keyword, paid_search_conversions.utm_term) as keyword,
        coalesce(paid_search_keywords_platform_stats.num_clicks, 0) as num_clicks,
        coalesce(paid_search_keywords_platform_stats.num_impressions, 0) as num_impressions,
        coalesce(paid_search_keywords_platform_stats.cost, 0) as cost,
        coalesce(paid_search_conversions.num_touchpoints, 0) as num_touchpoints,
        coalesce(paid_search_conversions.num_prospects, 0) as num_prospects,
        coalesce(paid_search_conversions.num_marketing_qualified, 0) as num_marketing_qualified,
        coalesce(paid_search_conversions.num_sales_ready, 0) as num_sales_ready,
        coalesce(paid_search_conversions.num_demo_occurred, 0) as num_demo_occurred,
        coalesce(paid_search_conversions.num_sales_working, 0) as num_sales_working,
        coalesce(paid_search_conversions.num_downloads, 0) as num_downloads,
        coalesce(paid_search_conversions.num_sales_qualified, 0) as num_sales_qualified,
        coalesce(paid_search_conversions.num_closed_won, 0) as num_closed_won,
        coalesce(paid_search_conversions.estimated_sqo_arr_forecast, 0) as estimated_sqo_arr_forecast,
        coalesce(paid_search_conversions.num_closed_won_d90, 0) as num_closed_won_d90
    from
        paid_search_keywords_platform_stats
        full outer join paid_search_conversions
            on paid_search_keywords_platform_stats.date_campaign_keyword = paid_search_conversions.date_campaign_keyword
),

final as (
    select
        psac.date_campaign_keyword,
        psac.traffic_date,
        psac.utm_medium,
        psac.utm_source,
        psac.utm_campaign,
        psac.keyword,
        coalesce(nullif(kpcm.business_unit, 'other'), 'no_business_unit_attributed') as business_unit,
        coalesce(nullif(kpcm.primary_product_code, 'other'), 'no_primary_product_attributed') as primary_product_code,
        psac.num_clicks,
        psac.num_impressions,
        psac.cost,
        psac.num_touchpoints,
        psac.num_prospects,
        psac.num_marketing_qualified,
        psac.num_sales_ready,
        psac.num_demo_occurred,
        psac.num_sales_working,
        psac.num_downloads,
        psac.num_sales_qualified,
        psac.num_closed_won,
        psac.estimated_sqo_arr_forecast,
        psac.num_closed_won_d90
    from
        paid_search_platform_stats_and_conversions as psac
        left join keyword_product_category_mapping as kpcm
            on psac.keyword = kpcm.keyword
)

select * from final
