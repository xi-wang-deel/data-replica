-- paid_search_keywords

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with paid_search_keywords_platform_stats as (
    select * from {{ ref('int_paid_search_keywords') }}
),

paid_search_conversions as (
    select * from {{ ref('int_paid_marketing_paid_search_conversions') }}
),

final as (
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
        paid_search_keywords_platform_stats.num_clicks,
        paid_search_keywords_platform_stats.num_impressions,
        paid_search_keywords_platform_stats.cost,
        paid_search_conversions.num_touchpoints,
        paid_search_conversions.num_prospects,
        paid_search_conversions.num_sales_ready,
        paid_search_conversions.num_demo_occurred,
        paid_search_conversions.num_sales_working,
        paid_search_conversions.num_downloads,
        paid_search_conversions.num_sales_qualified,
        paid_search_conversions.num_closed_won,
        paid_search_conversions.estimated_sqo_arr_forecast,
        paid_search_conversions.num_closed_won_d90
    from
        paid_search_keywords_platform_stats
        full outer join paid_search_conversions
            on paid_search_keywords_platform_stats.date_campaign_keyword = paid_search_conversions.date_campaign_keyword
)

select * from final
