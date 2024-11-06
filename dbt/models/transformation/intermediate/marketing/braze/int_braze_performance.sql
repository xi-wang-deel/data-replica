-- int_braze_performance

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with emails as (
    select * from {{ ref('int_braze_emails') }}
),

banners as (
    select * from {{ ref('int_braze_banners') }}
),

combine_email_banner as (
    select
        coalesce(emails.traffic_date, banners.traffic_date) as traffic_date,
        min(coalesce(emails.traffic_date, banners.traffic_date))
            over (partition by coalesce(emails.campaign_id, banners.campaign_id))
            as minimum_campaign_traffic_date,
        coalesce(emails.campaign_id, banners.campaign_id) as campaign_id,
        coalesce(emails.canvas_step_id, banners.canvas_step_id) as canvas_step_id,
        coalesce(emails.number_of_sends, 0) as email_sends,
        coalesce(emails.number_of_deliveries, 0) as email_delivered,
        coalesce(emails.number_of_opens, 0) as email_opens,
        coalesce(emails.unique_email_opens_in_campaign_all_time, 0) as unique_email_opens_in_campaign_all_time,
        coalesce(emails.number_of_clicks, 0) as email_clicks,
        coalesce(emails.unique_email_clicks_in_campaign_all_time, 0) as unique_email_clicks_in_campaign_all_time,
        coalesce(emails.number_of_unsubscribes, 0) as email_unsubscribes,
        coalesce(banners.number_of_sends, 0) as banner_sends,
        coalesce(banners.number_of_impressions, 0) as banner_impressions,
        coalesce(banners.unique_banner_impressions_in_campaign_all_time, 0) as unique_banner_impressions_in_campaign_all_time,
        coalesce(banners.number_of_clicks, 0) as banner_total_clicks,
        coalesce(banners.unique_banner_clicks_in_campaign_all_time, 0) as unique_banner_clicks_in_campaign_all_time,
        coalesce(banners.number_of_dismissals, 0) as banner_dismissals
    from
        emails
        full outer join
            banners
            on
                emails.traffic_date = banners.traffic_date
                and emails.campaign_id = banners.campaign_id
                and emails.canvas_step_id = banners.canvas_step_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date', 'campaign_id', 'canvas_step_id']) }} as braze_performance_unique_key,
        *,
        count(canvas_step_id) over (partition by campaign_id, traffic_date) as num_canvas_per_campaign_in_date,
        -- canvas_step_id = 'no_canvas_step_id' means it is a campaign, not a canvas as canvases has their IDs
        iff(canvas_step_id = 'no_canvas_step_id', false, true) as is_canvas
    from
        combine_email_banner
)

select * from final
