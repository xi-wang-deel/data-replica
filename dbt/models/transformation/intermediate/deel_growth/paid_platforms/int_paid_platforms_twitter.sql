-- int_paid_platforms_twitter.sql

{{ config(
    schema = 'marketing',
    materialized = 'view'
  ) }}


with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__twitter_ads_line_item_report') }}
),

campaign_names as (
    select * from {{ ref('stg_paid_platforms__twitter_ads_line_item_history') }}
),

current_names as (
    select
        campaign_id,
        campaign_name
    from campaign_names
    qualify row_number() over (partition by campaign_id order by updated_at desc) = 1
),

final as (
    select
        campaign_stats.traffic_date,
        null as iso_country_code_2,
        null as campaign_id,
        current_names.campaign_name,
        current_names.campaign_name as campaign_join_key,
        'twitter' as platform_source,
        'paid-social' as platform_medium,
        campaign_stats.num_clicks,
        campaign_stats.num_impressions,
        campaign_stats.cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from campaign_stats
        left join current_names
            on campaign_stats.campaign_id = current_names.campaign_id
)

select * from final
