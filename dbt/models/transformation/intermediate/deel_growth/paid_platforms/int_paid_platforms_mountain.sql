-- int_paid_platforms_mountain.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_groups as (
    select * from {{ ref('stg_paid_platforms__mountain_campaign_group') }}
),

campaign_mapping as (
    select * from {{ ref('stg_paid_platforms__mountain_campaign_group_info') }}
),

final as (
    select
        cg.traffic_date,
        null as iso_country_code_2,
        null as ad_id,
        null as ad_name,
        cg.campaign_id as campaign_id,
        cm.campaign_name,
        cm.campaign_name as campaign_join_key,
        'mntn' as platform_source,
        'ctv' as platform_medium,
        cg.num_clicks,
        cg.num_impressions,
        cg.cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from campaign_groups as cg
        left join campaign_mapping as cm
            on cg.campaign_id = cm.campaign_id
)

select * from final
