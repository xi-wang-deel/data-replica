-- int_paid_platforms_bing.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}


with campaign_stats as (
    select * from {{ ref('base_paid_platforms__bing') }}
),

campaign_names as (
    select * from {{ ref('stg_paid_platforms__bing_campaign_history') }}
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
        campaign_stats.iso_country_code_2,
        null as ad_id,
        null as ad_name,
        campaign_stats.campaign_id,
        current_names.campaign_name,
        campaign_stats.campaign_id::varchar as campaign_join_key,
        'bing' as platform_source,
        'paid-search' as platform_medium,
        'paid' as budget_team,
        campaign_stats.num_clicks,
        campaign_stats.num_impressions,
        campaign_stats.cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from campaign_stats
        left join current_names
            on campaign_stats.campaign_id = current_names.campaign_id
)

select * from final
