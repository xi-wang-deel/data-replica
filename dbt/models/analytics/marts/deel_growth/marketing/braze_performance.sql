-- braze_performance

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['bi_daily']
  )
}}

with braze_stats as (
    select * from {{ ref('int_braze_performance') }}
),

sqos as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'campaign_join_key']) }} as unique_key,
        reporting_date,
        campaign_join_key,
        sum(opportunities_sales_qualified_for_total) as opportunities_sales_qualified
    from {{ ref('int_lifecycle_marketing_conversions') }}
    where
        marketing_program = 'customer_braze_communications'
        and opportunities_sales_qualified_for_total > 0
    group by all
),

mqls as (
    select
        {{ dbt_utils.generate_surrogate_key(['marketing_qualified_at::date', 'utm_campaign']) }} as unique_key,
        marketing_qualified_at::date as reporting_date,
        utm_campaign as campaign_join_key,
        count(marketing_qualified_at) as demo_requests
    from {{ ref('int_account_user_marketing_qualification') }}
    where
        utm_source = 'braze'
        and marketing_qualified_reason in ('Website Direct Demo', 'Partner Demo')
    group by all
),

conversions_base as (
    select
        coalesce(m.unique_key, s.unique_key) as unique_key,
        coalesce(m.reporting_date, s.reporting_date) as reporting_date,
        coalesce(m.campaign_join_key, s.campaign_join_key) as campaign_join_key,
        coalesce(m.demo_requests, 0) as demo_requests,
        coalesce(s.opportunities_sales_qualified, 0) as opportunities_sales_qualified
    from mqls as m
        full outer join sqos as s
            on m.unique_key = s.unique_key
),

final as (
    select
        coalesce(bs.unique_key, cb.unique_key) as braze_performance_unique_key,
        coalesce(bs.traffic_date, cb.reporting_date) as traffic_date,
        min(bs.minimum_campaign_traffic_date) over (partition by coalesce(bs.campaign_id, cb.campaign_join_key)) as minimum_campaign_traffic_date,
        coalesce(bs.campaign_id, cb.campaign_join_key) as campaign_id,
        min(bs.is_canvas) over (partition by coalesce(bs.campaign_id, cb.campaign_join_key)) as is_canvas,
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
        coalesce(bs.unique_banner_sends_in_campaign_all_time, 0) as unique_banner_sends_in_campaign_all_time,
        coalesce(bs.banner_impressions, 0) as banner_impressions,
        coalesce(bs.unique_banner_impressions_in_campaign_all_time, 0) as unique_banner_impressions_in_campaign_all_time,
        coalesce(bs.banner_total_clicks, 0) as banner_total_clicks,
        coalesce(bs.unique_banner_clicks_in_campaign_all_time, 0) as unique_banner_clicks_in_campaign_all_time,
        coalesce(bs.banner_dismissals, 0) as banner_dismissals,
        -- aligning Braze vs conversion metrics grain
        coalesce(cb.opportunities_sales_qualified / coalesce(bs.num_canvas_per_campaign_in_date, 1), 0) as num_sales_qualified,
        coalesce(cb.demo_requests / coalesce(bs.num_canvas_per_campaign_in_date, 1), 0) as num_demo_requests
    from braze_stats as bs
        full outer join conversions_base as cb
            on
                bs.campaign_id = cb.campaign_join_key
                and bs.traffic_date = cb.reporting_date
)

select * from final
