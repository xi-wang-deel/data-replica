-- int_paid_platforms_google.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__google_user_location_campaign_view') }}
),

geo as (
    select * from {{ ref('stg_paid_platforms__google_geo_target') }}
),

current_names as (
    select
        campaign_id,
        campaign_name
    from campaign_stats
    qualify row_number() over (partition by campaign_id order by traffic_date desc) = 1
),

video_views_raw as (
    select * from {{ ref('stg_paid_platforms__google_video_views') }}
),

campaign_stats_formatted as (
    select
        campaign_stats.traffic_date,
        geo.iso_country_code_2,
        null as ad_id,
        null as ad_name,
        campaign_stats.campaign_id,
        campaign_stats.campaign_name,
        campaign_stats.campaign_id::varchar as campaign_join_key,
        campaign_stats.num_clicks,
        campaign_stats.num_impressions,
        campaign_stats.cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        case when campaign_stats.campaign_name ilike '%calculate%' then campaign_stats.num_conversions end as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from campaign_stats
        left join geo
            on campaign_stats.country_criterion_id = geo.country_criterion_id
),

video_views_formatted as (
    select
        video_views_raw.traffic_date,
        null as iso_country_code_2,
        null as ad_id,
        null as ad_name,
        video_views_raw.campaign_id,
        current_names.campaign_name,
        video_views_raw.campaign_id::varchar as campaign_join_key,
        null as num_clicks,
        null as num_impressions,
        null as cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        sum(video_views_raw.num_platform_video_views) as num_platform_video_views,
        sum(video_views_raw.num_platform_video_views_75) as num_platform_video_views_75
    from
        video_views_raw
        left join current_names
            on video_views_raw.campaign_id = current_names.campaign_id
    {{ dbt_utils.group_by(n=9) }} --noqa
),

unioned as (
    select * from campaign_stats_formatted
    union
    select * from video_views_formatted
),

final as (
    select
        traffic_date,
        upper(iso_country_code_2) as iso_country_code_2,
        ad_id,
        lower(ad_name) as ad_name,
        campaign_id,
        lower(campaign_name) as campaign_name,
        lower(campaign_join_key) as campaign_join_key,
        false as is_free_spend,
        case
            when split_part(campaign_name, '_', 4) = 'ytube' then 'youtube' else 'google'
        end as platform_source,
        case
            when split_part(campaign_name, '_', 4) = 'ytube' then 'paid-video'
            when split_part(campaign_name, '_', 5) = 'dis' then 'display'
            else 'paid-search'
        end as platform_medium,
        'paid' as budget_team,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost,
        sum(num_platform_engagements) as num_platform_engagements,
        sum(num_platform_form_submissions) as num_platform_form_submissions,
        sum(num_platform_calculate_conversions) as num_platform_calculate_conversions,
        sum(num_platform_video_views) as num_platform_video_views,
        sum(num_platform_video_views_75) as num_platform_video_views_75,
        null as num_attendees,
        null as num_events,
        null as num_downloads,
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
