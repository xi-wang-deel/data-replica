-- int_paid_platforms_stackadapt.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with stats_delivery as (
    select * from {{ ref('stg_paid_platforms__stackadapt_stats_delivery') }}
),

campaign as (
    select * from {{ ref('stg_paid_platforms__stackadapt_campaign') }}
),

final as (
    select
        sd.traffic_date,
        null as iso_country_code_2,
        null as ad_id,
        null as ad_name,
        sd.campaign_id,
        c.campaign_name,
        c.campaign_name as campaign_join_key,
        'stackadapt' as platform_source,
        case
            when sd.campaign_type = 'DisplayCampaign' then 'display'
            when sd.campaign_type = 'NativeCampaign' then 'native-ads'
        end as platform_medium,
        'paid' as budget_team,
        sd.num_clicks,
        sd.num_impressions,
        sd.cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from
        stats_delivery as sd
        left join campaign as c
            on sd.campaign_id = c.campaign_id
)

select * from final
