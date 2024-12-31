-- acquisition_marketing_performance_product_daily

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

with platform_stats as (
    select * from {{ ref('int_acquisition_marketing_platforms') }}
),

conversions as (
    select * from {{ ref('int_acquisition_marketing_conversions') }}
),

final as (
    select
        coalesce(ps.unique_key, c.unique_key) as unique_key,
        coalesce(ps.unique_key_wo_product, c.unique_key_wo_product) as unique_key_wo_product, -- to be used to join on in looker model
        coalesce(ps.reporting_date, c.reporting_date) as reporting_date,
        coalesce(ps.funnel_stage, c.funnel_stage) as funnel_stage,
        coalesce(ps.marketing_program, c.marketing_program) as marketing_program,
        coalesce(ps.marketing_team, c.marketing_team) as marketing_team,
        coalesce(ps.traffic_source, c.traffic_source) as traffic_source,
        coalesce(ps.campaign_join_key, c.campaign_join_key) as campaign_join_key,
        coalesce(ps.ad_name, c.ad_name) as ad_name,
        coalesce(ps.country_code, c.country_code) as country_code,
        coalesce(ps.region, c.region) as region,
        coalesce(ps.sub_region, c.sub_region) as sub_region,
        coalesce(ps.segment, c.segment) as segment,
        coalesce(ps.business_unit, c.business_unit) as business_unit,
        coalesce(ps.primary_product_code, c.primary_product_code) as primary_product_code,
        ps.cost,
        ps.clicks,
        ps.impressions,
        ps.platform_engagements,
        ps.platform_form_submissions,
        ps.platform_calculate_conversions,
        ps.platform_video_views,
        ps.platform_video_views_75,
        ps.attendees,
        ps.events,
        ps.downloads,
        ps.website_sessions,
        ps.user_sessions,
        ps.demo_booked_sessions,
        ps.call_booked_sessions,
        ps.resource_download_sessions,
        ps.organic_clicks,
        ps.organic_impressions,
        ps.emails_sent,
        ps.emails_opened,
        ps.emails_clicked,
        ps.emails_delivered,
        ps.emails_unsubscribed,
        c.prospects,
        c.prospects_sales_working,
        c.prospects_demo_occurred,
        c.prospects_sales_ready,
        c.opportunities_sales_qualified,
        c.opportunities_sales_qualified_marketing_direct,
        c.opportunities_sales_qualified_marketing_influenced,
        c.opportunities_closed_won,
        c.opportunities_closed_won_marketing_direct,
        c.opportunities_closed_won_marketing_influenced,
        c.pipeline_mrr,
        c.pipeline_mrr_marketing_direct,
        c.pipeline_mrr_marketing_influenced,
        c.estimated_arr_forecast,
        c.estimated_arr_forecast_marketing_direct,
        c.estimated_arr_forecast_marketing_influenced
    from
        platform_stats as ps
        full outer join conversions as c
            on ps.unique_key = c.unique_key
)

select * from final
