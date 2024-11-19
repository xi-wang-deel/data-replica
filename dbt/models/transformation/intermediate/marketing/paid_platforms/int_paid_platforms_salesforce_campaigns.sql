-- int_paid_platforms_salesforce_campaigns.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select
        *,
        iff(contains(utm_campaign, ':'), split_part(utm_campaign, ':', 1), null) as medium,
        iff(contains(utm_campaign, ':'), split_part(utm_campaign, ':', 2), null) as source,
        iff(contains(utm_campaign, ':'), split_part(utm_campaign, ':', 3), null) as campaign,
        split_part(campaign, '_', 1) as region,
        split_part(split_part(campaign, '-', 3), '_', 1) as country
    from {{ ref('stg_salesforce_deel__campaigns') }}
    where
        utm_campaign is not null
        and start_date is not null
        and (
            campaign_type in ('Tradeshow', 'Hosted Event', 'Webinar')
            or is_download_campaign = true
        )
),

campaign_members as (
    select
        campaign_id,
        count(campaign_member_id) as num_campaign_members
    from {{ ref('stg_salesforce_deel__campaign_members') }}
    group by 1
),

aggregated as (
    select
        cs.start_date as traffic_date,
        cs.campaign_name,
        cs.campaign_name as campaign_join_key,
        cs.source as platform_source,
        cs.medium as platform_medium,
        upper(cs.country) as iso_country_code_2,
        coalesce(sum(cs.cost), 0) as cost,
        coalesce(sum(case when cs.campaign_type in ('Tradeshow', 'Hosted Event', 'Webinar') then cm.num_campaign_members end), 0) as num_attendees,
        count(distinct case when cs.campaign_type in ('Tradeshow', 'Hosted Event', 'Webinar') then cs.campaign_id end) as num_events,
        coalesce(sum(case when cs.is_download_campaign = true then cm.num_campaign_members end), 0) as num_downloads
    from campaign_stats as cs
        left join campaign_members as cm on cs.campaign_id = cm.campaign_id
    group by all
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
    from aggregated
)

select * from final
