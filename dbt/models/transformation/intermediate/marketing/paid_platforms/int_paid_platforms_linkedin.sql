-- int_paid_platforms_linkedin.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__funnel_data_linkedin') }}
),

final as (
    select
        traffic_date,
        null as iso_country_code_2,
        ad_id,
        ad_name,
        campaign_id,
        campaign_name,
        campaign_name as campaign_join_key,
        'linkedin' as platform_source,
        case
            when split_part(split_part(campaign_name, '_', 6), '-', 3) = 'ctv' then 'ctv' else 'paid-social'
        end as platform_medium,
        'paid' as budget_team,
        num_clicks,
        num_impressions,
        cost,
        num_platform_engagements,
        num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        num_platform_video_views,
        num_platform_video_views_75
    from campaign_stats
    where traffic_date is not null
)

select * from final
