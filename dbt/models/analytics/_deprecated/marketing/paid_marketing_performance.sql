-- paid_marketing_performance.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['daily'],
    enabled = False
) }}

with platform_stats as (
    select * from {{ ref('int_paid_platforms') }}
    where budget_team = 'paid'
),

conversions as (
    select * from {{ ref('int_paid_marketing_conversions') }}
),

final as (
    select
        coalesce(
            platform_stats.date_campaign_country_id,
            conversions.date_campaign_country_id
        ) as date_campaign_country_id,
        coalesce(
            platform_stats.traffic_date,
            conversions.touched_date
        ) as traffic_date,
        coalesce(
            platform_stats.platform_medium,
            conversions.utm_medium
        ) as utm_medium,
        coalesce(
            platform_stats.platform_source,
            conversions.utm_source
        ) as utm_source,
        coalesce(
            platform_stats.campaign_join_key,
            conversions.utm_campaign
        ) as utm_campaign,
        coalesce(
            platform_stats.ad_name,
            conversions.utm_content
        ) as utm_content,
        coalesce(
            platform_stats.iso_country_code_2,
            conversions.iso_country_code_2
        ) as iso_country_code_2,
        -- LinkedIn provides free spend quotas where costs are reported by the API but not actually billed.
        -- get that at campaign level whether it is from free spend or not
        coalesce(
            max(platform_stats.is_free_spend) over (partition by coalesce(platform_stats.campaign_join_key, conversions.utm_campaign)),
            false
        ) as is_free_spend,
        platform_stats.num_clicks,
        platform_stats.num_impressions,
        platform_stats.cost,
        platform_stats.num_platform_engagements,
        platform_stats.num_platform_form_submissions,
        platform_stats.num_platform_calculate_conversions,
        platform_stats.num_platform_video_views,
        platform_stats.num_platform_video_views_75,
        conversions.num_touchpoints,
        conversions.num_prospects,
        conversions.num_marketing_qualified,
        conversions.num_sales_ready,
        conversions.num_demo_occurred,
        conversions.num_sales_working,
        conversions.num_downloads,
        conversions.num_opportinities,
        conversions.num_sales_qualified,
        conversions.num_closed_won,
        conversions.pipeline_arr_generated,
        conversions.pipeline_arr_open,
        conversions.closed_won_arr_forecast,
        conversions.realized_revenue,
        conversions.estimated_sqo_arr_forecast,
        conversions.num_closed_won_d90
    from
        platform_stats
        full outer join conversions
            on platform_stats.date_campaign_country_id = conversions.date_campaign_country_id
)

select * from final
