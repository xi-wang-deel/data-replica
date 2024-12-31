-- lifecycle_marketing_performance_daily

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

-- platform and conversion data are split by product code; aggregate for overall totals.
with platform_stats_aggregated as (
    select
        unique_key_wo_product as unique_key,
        reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        sum(emails_sent) as emails_sent,
        sum(emails_opened) as emails_opened,
        sum(emails_clicked) as emails_clicked,
        sum(emails_delivered) as emails_delivered,
        sum(emails_unsubscribed) as emails_unsubscribed,
        sum(banners_sent) as banners_sent,
        sum(banners_clicked) as banners_clicked,
        sum(banners_unsubscribed) as banners_unsubscribed,
        sum(banners_viewed) as banners_viewed,
    from {{ ref('int_lifecycle_marketing_platforms') }}
    group by all
),

conversions_aggregated as (
    select
        unique_key_wo_product as unique_key,
        reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        sum(opportunities_sales_qualified_for_total) as opportunities_sales_qualified,
        sum(opportunities_sales_qualified_marketing_direct_for_total) as opportunities_sales_qualified_marketing_direct,
        sum(opportunities_sales_qualified_marketing_influenced_for_total) as opportunities_sales_qualified_marketing_influenced,
        sum(opportunities_closed_won_for_total) as opportunities_closed_won,
        sum(opportunities_closed_won_marketing_direct_for_total) as opportunities_closed_won_marketing_direct,
        sum(opportunities_closed_won_marketing_influenced_for_total) as opportunities_closed_won_marketing_influenced,
        sum(pipeline_mrr) as pipeline_mrr,
        sum(pipeline_mrr_marketing_direct) as pipeline_mrr_marketing_direct,
        sum(pipeline_mrr_marketing_influenced) as pipeline_mrr_marketing_influenced,
        sum(estimated_arr_forecast) as estimated_arr_forecast,
        sum(estimated_arr_forecast_marketing_direct) as estimated_arr_forecast_marketing_direct,
        sum(estimated_arr_forecast_marketing_influenced) as estimated_arr_forecast_marketing_influenced
    from {{ ref('int_lifecycle_marketing_conversions') }}
    group by all
),

final as (
    select
        coalesce(pas.unique_key, ca.unique_key) as unique_key,
        coalesce(pas.reporting_date, ca.reporting_date) as reporting_date,
        coalesce(pas.funnel_stage, ca.funnel_stage) as funnel_stage,
        coalesce(pas.marketing_program, ca.marketing_program) as marketing_program,
        coalesce(pas.marketing_team, ca.marketing_team) as marketing_team,
        coalesce(pas.traffic_source, ca.traffic_source) as traffic_source,
        coalesce(pas.segment, ca.segment) as segment,
        coalesce(pas.region, ca.region) as region,
        coalesce(pas.sub_region, ca.sub_region) as sub_region,
        coalesce(pas.country_code, ca.country_code) as country_code,
        coalesce(pas.campaign_join_key, ca.campaign_join_key) as campaign_join_key,
        pas.emails_sent,
        pas.emails_opened,
        pas.emails_clicked,
        pas.emails_delivered,
        pas.emails_unsubscribed,
        pas.banners_sent,
        pas.banners_clicked,
        pas.banners_unsubscribed,
        pas.banners_viewed,
        ca.opportunities_sales_qualified,
        ca.opportunities_sales_qualified_marketing_direct,
        ca.opportunities_sales_qualified_marketing_influenced,
        ca.opportunities_closed_won,
        ca.opportunities_closed_won_marketing_direct,
        ca.opportunities_closed_won_marketing_influenced,
        ca.pipeline_mrr,
        ca.pipeline_mrr_marketing_direct,
        ca.pipeline_mrr_marketing_influenced,
        ca.estimated_arr_forecast,
        ca.estimated_arr_forecast_marketing_direct,
        ca.estimated_arr_forecast_marketing_influenced
    from
        platform_stats_aggregated as pas
        full outer join conversions_aggregated as ca
            on pas.unique_key = ca.unique_key
)

select * from final
