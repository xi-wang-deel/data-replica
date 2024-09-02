-- int_paid_platforms_peoplemanagingpeople.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with listicle_stats as (
    select * from {{ ref('stg_paid_platforms__peoplemanagingpeople') }}
),

campaign_mapping as (
    select *
    from {{ ref('stg_google_sheets_deel__paid_platforms_campaign_name_mapping') }}
    where
        utm_medium = 'paid-listicle'
        and utm_source = 'peoplemanagingpeople'
),

final as (
    select
        l.traffic_date,
        null as iso_country_code_2,
        null as ad_id,
        c.ad_name,
        null as campaign_id,
        c.campaign_name,
        c.campaign_name as campaign_join_key,
        'peoplemanagingpeople' as platform_source,
        'paid-listicle' as platform_medium,
        'paid' as budget_team,
        l.num_clicks,
        l.num_impressions,
        l.cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from listicle_stats as l
        left join campaign_mapping as c
            on l.listicle_name = c.listicle_name
)

select * from final
