-- int_paid_platforms_salesforce_campaigns.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_salesforce_deel__campaigns') }}
    where
        utm_campaign is not null
        and start_date is not null
        and campaign_type in ('Tradeshow', 'Hosted Event', 'Webinar')
),

final as (
    select
        start_date as traffic_date,
        null as iso_country_code_2,
        null as ad_id,
        null as ad_name,
        null as campaign_id,
        campaign_name,
        campaign_name as campaign_join_key,
        'na' as platform_source, -- TO DO: platform_source value must be defined
        'na' as platform_medium, -- TO DO: platform_medium value must be defined
        case
            when
                split_part(campaign_name, '_', 4) in ('tshowsponsorship', 'tshowattendance', 'tshowsponsorship', 'event', 'hostedevent', 'webinar')
                then 'event'
            when split_part(campaign_name, '_', 4) in ('mngmtevents', 'strongoak', 'intevent', 'intwebinar') then 'international'
        end as budget_team,
        null as num_clicks,
        null as num_impressions,
        coalesce(cost, 0) as cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from campaign_stats
)

select * from final
