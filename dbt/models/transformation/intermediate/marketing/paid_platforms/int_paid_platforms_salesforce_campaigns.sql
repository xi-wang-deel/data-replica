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
        split_part(split_part(campaign, '-', 3), '_', 1) as iso_country_code_2
    from {{ ref('stg_salesforce_deel__campaigns') }}
),

campaign_members as (
    select *
    from {{ ref('stg_salesforce_deel__campaign_members') }}
),

-- for conversions get UTM params from campaign members
conversions_base as (
    select
        coalesce(cm.event_date, cm.created_at::date) as traffic_date,
        lower(cm.utm_campaign) as campaign_name,
        lower(cm.utm_campaign) as campaign_join_key,
        lower(cm.utm_source) as platform_source,
        lower(cm.utm_medium) as platform_medium,
        cs.iso_country_code_2,
        count(distinct iff(cs.is_download_campaign = true, cm.campaign_member_id, null)) as num_downloads,
        count(distinct iff(cs.is_event = true, cm.campaign_member_id, null)) as num_attendees,
        null as num_events,
        null as cost
    from campaign_members as cm
        left join campaign_stats as cs
            on cm.campaign_id = cs.campaign_id
    where cs.is_download_campaign = true
       or cs.is_event = true
    group by all
),

costs_base as (
    select
        traffic_date,
        lower(coalesce(campaign, campaign_name)) as campaign_name,
        lower(coalesce(campaign, campaign_name)) as campaign_join_key,
        lower(platform_source) as platform_source,
        lower(platform_medium) as platform_medium,
        iso_country_code_2,
        null as num_downloads,
        null as num_attendees,
        count(distinct iff(is_event = true, campaign_id, null)) as num_events,
        sum(cost) as cost
    from campaign_stats
    where is_download_campaign = true
       or is_event = true
    group by all
),

unioned as (
    select * from conversions_base

    union all

    select * from costs_base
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
        sum(cost) as cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75,
        sum(num_attendees) as num_attendees,
        sum(num_events) as num_events,
        sum(num_downloads) as num_downloads,
        {{ dbt_utils.generate_surrogate_key(['traffic_date',
                                    'platform_source',
                                    'platform_medium',
                                    'campaign_join_key',
                                    'ad_name',
                                    'iso_country_code_2'
                                    ]
                                      ) }} as date_campaign_country_id
    from unioned
    group by all
)

select * from final
