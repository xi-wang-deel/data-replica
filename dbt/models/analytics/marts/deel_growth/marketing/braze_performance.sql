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
    select * from {{ ref('int_braze_performance') }}
),

conversions as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'campaign_join_key']) }} as unique_key,
        reporting_date,
        campaign_join_key,
        sum(opportunities_sales_qualified_for_total) as opportunities_sales_qualified
    from {{ ref('int_lifecycle_marketing_conversions') }}
    where marketing_program = 'customer_braze_communications'
    group by all
),

final as (
    select
        coalesce(bs.unique_key, c.unique_key) as braze_performance_unique_key,
        coalesce(bs.traffic_date, c.reporting_date) as traffic_date,
        min(bs.minimum_campaign_traffic_date) over (partition by coalesce(bs.campaign_id, c.campaign_join_key)) as minimum_campaign_traffic_date,
        coalesce(bs.campaign_id, c.campaign_join_key) as campaign_id,
        min(bs.is_canvas) over (partition by coalesce(bs.campaign_id, c.campaign_join_key)) as is_canvas,
        -- if data is coming only from conversions canvas_step_id will be 'no_canvas_step_id' even if is_canvas = TRUE !
        coalesce(bs.canvas_step_id, 'no_canvas_step_id') as canvas_step_id,
        coalesce(bs.campaign_channel, 'no_channel_attributed') as campaign_channel,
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
        coalesce(c.opportunities_sales_qualified / coalesce(bs.num_canvas_per_campaign_in_date, 1), 0) as num_sales_qualified
    from braze_stats as bs
        full outer join conversions as c
            on
                bs.campaign_id = c.campaign_join_key
                and bs.traffic_date = c.reporting_date
)

select * from final
