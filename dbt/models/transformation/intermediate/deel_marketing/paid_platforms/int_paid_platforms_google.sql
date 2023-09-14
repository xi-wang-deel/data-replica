-- int_paid_platforms_google.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__google_user_location_campaign_view') }}
),

geo as (
    select * from {{ ref('stg_paid_platforms__google_geo_target') }}
),

final as (
    select
        campaign_stats.traffic_date,
        geo.iso_country_code_2,
        campaign_stats.campaign_id,
        campaign_stats.campaign_name,
        campaign_stats.campaign_id::varchar as campaign_join_key,
        case
            when split_part(campaign_stats.campaign_name, '_', 4) = 'ytube' then 'youtube' else 'google'
        end as platform_source,
        case
            when split_part(campaign_stats.campaign_name, '_', 4) = 'ytube' then 'paid-video'
            when split_part(campaign_stats.campaign_name, '_', 5) = 'dis' then 'display'
            else 'paid-search'
        end as platform_medium,
        campaign_stats.num_clicks,
        campaign_stats.num_impressions,
        campaign_stats.cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_video_views
    from campaign_stats
    left join geo
        on campaign_stats.country_criterion_id = geo.country_criterion_id
)

select * from final
