-- int_paid_platforms_peoplemanagingpeople.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__peoplemanagingpeople') }}
),

final as (
    select
        traffic_date,
        null as iso_country_code_2,
        null as ad_id,
        null as ad_name,
        null as campaign_id,
        campaign_name,
        campaign_name as campaign_join_key,
        'peoplemanagingpeople' as platform_source,
        'paid-listicle' as platform_medium,
        num_clicks,
        num_impressions,
        cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from campaign_stats
)

select * from final
