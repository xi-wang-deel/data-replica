-- braze_performance

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with braze_stats as (
    select
        *,
        count(canvas_step_id) over (partition by campaign_id, traffic_date) as num_canvas_per_campaign_in_date
    from {{ ref('int_braze_performance') }}
),

conversions as (
    select * from {{ ref('int_lifecycle_marketing_conversions') }}
),

final as (
    select
        coalesce(bs.braze_performance_unique_key, c.date_campaign_id) as braze_performance_unique_key,
        coalesce(bs.traffic_date, c.sales_qualified_date) as traffic_date,
        coalesce(bs.minimum_campaign_traffic_date, c.minimum_campaign_sales_qualified_date) as minimum_campaign_traffic_date,
        coalesce(bs.campaign_id, c.utm_campaign) as campaign_id,
        coalesce(bs.canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        coalesce(bs.email_sends, 0) as email_sends,
        coalesce(bs.email_delivered, 0) as email_delivered,
        coalesce(bs.email_opens, 0) as email_opens,
        coalesce(bs.unique_email_opens_in_campaign_all_time, 0) as unique_email_opens_in_campaign_all_time,
        coalesce(bs.email_clicks, 0) as email_clicks,
        coalesce(bs.unique_email_clicks_in_campaign_all_time, 0) as unique_email_clicks_in_campaign_all_time,
        coalesce(bs.email_unsubscribes, 0) as email_unsubscribes,
        coalesce(bs.banner_sends, 0) as banner_sends,
        coalesce(bs.banner_impressions, 0) as banner_impressions,
        coalesce(bs.unique_banner_impressions_in_campaign_all_time, 0) as unique_banner_impressions_in_campaign_all_time,
        coalesce(bs.banner_total_clicks, 0) as banner_total_clicks,
        coalesce(bs.unique_banner_clicks_in_campaign_all_time, 0) as unique_banner_clicks_in_campaign_all_time,
        coalesce(bs.banner_dismissals, 0) as banner_dismissals,
        -- aligning Braze vs conversion metrics grain
        coalesce(c.num_sales_qualified / coalesce(bs.num_canvas_per_campaign_in_date, 1), 0) as num_sales_qualified
    from braze_stats as bs
        full outer join conversions as c
            on
                bs.campaign_id = c.utm_campaign
                and bs.traffic_date = c.sales_qualified_date
)

select * from final
