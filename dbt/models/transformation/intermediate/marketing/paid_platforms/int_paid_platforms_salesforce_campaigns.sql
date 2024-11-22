-- int_paid_platforms_salesforce_campaigns.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select
        *,
        coalesce(start_date, campaign_created_at::date) as traffic_date,
        iff(contains(utm_campaign, ':'), split_part(utm_campaign, ':', 1), null) as platform_medium,
        iff(contains(utm_campaign, ':'), split_part(utm_campaign, ':', 2), null) as platform_source,
        iff(contains(utm_campaign, ':'), split_part(utm_campaign, ':', 3), null) as campaign,
        split_part(split_part(campaign, '-', 3), '_', 1) as iso_country_code_2,
    from {{ ref('stg_salesforce_deel__campaigns') }}
),

campaign_members as (
    select
        campaign_id,
        count(campaign_member_id) as num_campaign_members
    from {{ ref('stg_salesforce_deel__campaign_members') }}
    group by 1
),

events_base as (
    select
        cs.traffic_date,
        cs.campaign as campaign_name,
        cs.campaign as campaign_join_key,
        cs.platform_source,
        cs.platform_medium,
        cs.iso_country_code_2,
        coalesce(sum(cs.cost), 0) as cost,
        count(cs.campaign_id) as num_events,
        coalesce(sum(num_campaign_members), 0) as num_attendees,
        null as num_downloads
    from campaign_stats as cs
        left join campaign_members as cm
            on cs.campaign_id = cm.campaign_id
    where cs.campaign_type in ('Tradeshow', 'Hosted Event', 'Webinar')
    group by all
),

downloads_base as (
    select
        cs.traffic_date,
        cs.campaign_name as campaign_name,
        cs.campaign_name as campaign_join_key,
        cs.platform_source,
        cs.platform_medium,
        cs.iso_country_code_2,
        coalesce(sum(cs.cost), 0) as cost,
        null as num_events,
        null as num_attendees,
        coalesce(sum(num_campaign_members), 0) as num_downloads
    from campaign_stats as cs
        left join campaign_members as cm
            on cs.campaign_id = cm.campaign_id
    where cs.is_download_campaign = true
    group by all
),

unioned as (
    select * from events_base

    union all

    select * from downloads_base
),

final as (
    select
        traffic_date,
        iso_country_code_2,
        null as ad_id,
        null as ad_name,
        null as campaign_id,
        campaign_name,
        campaign_join_key,
        false as is_free_spend,
        platform_source,
        platform_medium,
        null as num_clicks,
        null as num_impressions,
        null as budget_team,
        cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75,
        num_attendees,
        num_events,
        num_downloads,
        {{ dbt_utils.generate_surrogate_key(['traffic_date',
                                    'platform_source',
                                    'platform_medium',
                                    'campaign_join_key',
                                    'ad_name',
                                    'iso_country_code_2'
                                    ]
                                      ) }} as date_campaign_country_id
    from unioned
)

select * from final
