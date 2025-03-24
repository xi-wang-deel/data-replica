-- int_paid_platforms_stackadapt

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
  ) }}

-- Pre-2025
with stats_delivery as (
    select * from {{ ref('stg_paid_platforms__stackadapt_stats_delivery') }}
    where traffic_date < '2025-01-01'
),

-- Post-2025
stats_delivery_campaign as (
    select * from {{ ref('stg_paid_platforms__stackadapt_stats_delivery_campaign') }}
    where traffic_date >= '2025-01-01'
),

campaign as (
    select * from {{ ref('stg_paid_platforms__stackadapt_campaign') }}
),

stats_base as (
    select * from stats_delivery

    union all

    select * from stats_delivery_campaign
),

aggregated as (
    select
        traffic_date,
        campaign_id,
        case
            when campaign_type = 'DisplayCampaign' then 'display'
            when campaign_type = 'NativeCampaign' then 'native-ads'
            when campaign_type = 'CtvCampaign' then 'ctv'
        end as platform_medium,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost
    from stats_base
    group by 1, 2, 3
),

final as (
    select
        a.traffic_date,
        null as iso_country_code_2,
        null as ad_id,
        null as ad_name,
        a.campaign_id,
        c.campaign_name as campaign_name,
        c.campaign_name as campaign_join_key,
        false as is_free_spend,
        'stackadapt' as platform_source,
        a.platform_medium,
        'paid' as budget_team,
        a.num_clicks,
        a.num_impressions,
        a.cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75,
        null as num_attendees,
        null as num_events,
        null as num_downloads,
        {{ dbt_utils.generate_surrogate_key(
            ['a.traffic_date', 'platform_source', 'a.platform_medium', 'campaign_join_key', 'a.campaign_id']
        ) }} as date_campaign_country_id
    from
        aggregated as a
        left join campaign as c
            on a.campaign_id = c.campaign_id
)

select * from final
