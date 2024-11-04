-- acquisition_marketing_performance_daily

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

-- platform and conversion data are split by product code; aggregate for overall totals.
with platform_stats_aggregated as (
    select
        date_campaign_country_id,
        traffic_date,
        iso_country_code_2,
        marketing_program,
        marketing_team,
        campaign_join_key,
        campaign_sub_region,
        company_size,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost,
        sum(num_platform_engagements) as num_platform_engagements,
        sum(num_platform_form_submissions) as num_platform_form_submissions,
        sum(num_platform_calculate_conversions) as num_platform_calculate_conversions,
        sum(num_platform_video_views) as num_platform_video_views,
        sum(num_platform_video_views_75) as num_platform_video_views_75,
        sum(num_attendees) as num_attendees,
        sum(num_events) as num_events
    from {{ ref('int_acquisition_platforms') }}
    group by all
),

conversions_aggregated as (
    select
        date_campaign_country_id,
        report_date,
        iso_country_code_2,
        marketing_program,
        marketing_team,
        utm_campaign,
        sub_region,
        segment,
        sum(num_sales_ready_accounts) as num_sales_ready_accounts,
        sum(num_sales_working_accounts) as num_sales_working_accounts,
        sum(num_demo_occurred_accounts) as num_demo_occurred_accounts,
        sum(num_marketing_qualified_accounts) as num_marketing_qualified_accounts,
        sum(num_sales_qualified_for_total) as num_sales_qualified,
        sum(num_marketing_direct_sqo_for_total) as num_marketing_direct_sqo,
        sum(num_marketing_influenced_sqo_for_total) as num_marketing_influenced_sqo,
        sum(num_closed_won_for_total) as num_closed_won,
        sum(num_marketing_direct_closed_won_for_total) as num_marketing_direct_closed_won,
        sum(num_marketing_influenced_closed_won_for_total) as num_marketing_influenced_closed_won,
        sum(pipeline_mrr_sales_qualified) as pipeline_mrr_sales_qualified,
        sum(pipeline_mrr_marketing_direct_sqo) as pipeline_mrr_marketing_direct_sqo,
        sum(pipeline_mrr_marketing_influenced_sqo) as pipeline_mrr_marketing_influenced_sqo,
        sum(estimated_arr_forecast_sales_qualified) as estimated_arr_forecast_sales_qualified,
        sum(estimated_arr_forecast_marketing_direct_sqo) as estimated_arr_forecast_marketing_direct_sqo,
        sum(estimated_arr_forecast_marketing_influenced_sqo) as estimated_arr_forecast_marketing_influenced_sqo
    from {{ ref('int_acquisition_marketing_conversions') }}
    group by all
),

final as (
    select
        coalesce(
            pas.date_campaign_country_id,
            ca.date_campaign_country_id
        ) as date_campaign_country_id,
        coalesce(
            pas.traffic_date,
            ca.report_date
        ) as report_date,
        coalesce(
            pas.marketing_program,
            ca.marketing_program
        ) as marketing_program,
        coalesce(
            pas.marketing_team,
            ca.marketing_team
        ) as marketing_team,
        coalesce(
            pas.campaign_join_key,
            ca.utm_campaign
        ) as utm_campaign,
        coalesce(
            pas.iso_country_code_2,
            ca.iso_country_code_2
        ) as iso_country_code_2,
        coalesce(
            pas.campaign_sub_region,
            ca.sub_region
        ) as sub_region,
        coalesce(
            pas.company_size,
            ca.segment
        ) as segment,
        pas.cost,
        pas.num_clicks,
        pas.num_impressions,
        pas.num_platform_form_submissions,
        pas.num_attendees,
        pas.num_events,
        ca.num_sales_ready_accounts,
        ca.num_sales_working_accounts,
        ca.num_demo_occurred_accounts,
        ca.num_marketing_qualified_accounts,
        ca.num_sales_qualified,
        ca.num_marketing_direct_sqo,
        ca.num_marketing_influenced_sqo,
        ca.num_closed_won,
        ca.num_marketing_direct_closed_won,
        ca.num_marketing_influenced_closed_won,
        ca.pipeline_mrr_sales_qualified,
        ca.pipeline_mrr_marketing_direct_sqo,
        ca.pipeline_mrr_marketing_influenced_sqo,
        ca.estimated_arr_forecast_sales_qualified,
        ca.estimated_arr_forecast_marketing_direct_sqo,
        ca.estimated_arr_forecast_marketing_influenced_sqo
    from
        platform_stats_aggregated as pas
        full outer join conversions_aggregated as ca
            on pas.date_campaign_country_id = ca.date_campaign_country_id
)

select * from final
