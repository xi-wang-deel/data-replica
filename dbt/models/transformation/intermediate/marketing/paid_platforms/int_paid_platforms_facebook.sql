-- int_paid_platforms_facebook.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}


with ads_raw as (
    select *
    from {{ ref('stg_paid_platforms__facebook_ad_country_insights') }}
    where traffic_date >= '2022-10-01'
),

campaigns_raw as (
    -- Facebook's ad stats only date back to mid Sept 2022, use campaigns before that
    select
        * exclude unique_key,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from {{ ref('stg_paid_platforms__facebook_adset_country_insights') }}
    where traffic_date < '2022-10-01'
),

ad_actions as (
    select
        traffic_date,
        ad_id,
        sum(case when platform_action = 'post_engagement' then platform_action_value end) as num_platform_engagements,
        sum(case
            when platform_action = 'onsite_conversion.lead_grouped'
                then platform_action_value
        end) as num_platform_form_submissions
    from {{ ref('stg_paid_platforms__facebook_ad_country_insights_actions') }}
    where traffic_date >= '2022-10-01'
    group by 1, 2
),

ad_conversions as (
    select
        traffic_date,
        ad_id,
        sum(case when platform_conversion = 'offsite_conversion.fb_pixel_custom.Calculate' then platform_conversion_value end)
            as num_platform_calculate_conversions
    from {{ ref('stg_paid_platforms__facebook_ad_country_insights_conversions') }}
    where traffic_date >= '2022-10-01'
    group by 1, 2
),

video_actions_raw as (
    select * from {{ ref('stg_paid_platforms__facebook_video_views_video_play_actions') }}
    union
    select * from {{ ref('stg_paid_platforms__facebook_video_views_video_p_75_watched_actions') }}
),

video_actions as (
    select
        traffic_date,
        ad_id,
        case
            when platform_action = 'video_view'
                then platform_action_value
        end as num_platform_video_views,
        case
            when platform_action = 'video_p_75_watched'
                then platform_action_value
        end as num_platform_video_views_75
    from video_actions_raw
),

current_names as (
    select
        ad_id,
        ad_name
    from ads_raw
    qualify row_number() over (partition by ad_id order by traffic_date desc) = 1
),

current_campaigns as (
    select
        ad_id,
        campaign_id,
        campaign_name
    from ads_raw
    qualify row_number() over (partition by ad_id order by traffic_date desc) = 1
),

ads_formatted as (
    select
        traffic_date,
        ad_id,
        ad_name,
        campaign_id,
        campaign_name,
        iso_country_code_2,
        num_clicks,
        num_impressions,
        cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from ads_raw
),

ad_actions_formatted as (
    select
        ad_actions.traffic_date,
        ad_actions.ad_id,
        current_names.ad_name,
        current_campaigns.campaign_id,
        current_campaigns.campaign_name,
        null as iso_country_code_2,
        null as num_clicks,
        null as num_impressions,
        null as cost,
        ad_actions.num_platform_engagements,
        ad_actions.num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from
        ad_actions
        left join current_names
            on ad_actions.ad_id = current_names.ad_id
        left join current_campaigns
            on ad_actions.ad_id = current_campaigns.ad_id
),

ad_conversions_formatted as (
    select
        ad_conversions.traffic_date,
        ad_conversions.ad_id,
        current_names.ad_name,
        current_campaigns.campaign_id,
        current_campaigns.campaign_name,
        null as iso_country_code_2,
        null as num_clicks,
        null as num_impressions,
        null as cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        ad_conversions.num_platform_calculate_conversions,
        null as num_platform_video_views,
        null as num_platform_video_views_75
    from
        ad_conversions
        left join current_names
            on ad_conversions.ad_id = current_names.ad_id
        left join current_campaigns
            on ad_conversions.ad_id = current_campaigns.ad_id
),

video_actions_formatted as (
    select
        video_actions.traffic_date,
        video_actions.ad_id,
        current_names.ad_name,
        current_campaigns.campaign_id,
        current_campaigns.campaign_name,
        null as iso_country_code_2,
        null as num_clicks,
        null as num_impressions,
        null as cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_calculate_conversions,
        video_actions.num_platform_video_views,
        video_actions.num_platform_video_views_75
    from
        video_actions
        left join current_names
            on video_actions.ad_id = current_names.ad_id
        left join current_campaigns
            on video_actions.ad_id = current_campaigns.ad_id
),

unioned as (
    select * from ads_formatted
    union
    select * from ad_actions_formatted
    union
    select * from ad_conversions_formatted
    union
    select * from video_actions_formatted
    union
    select * from campaigns_raw
),

final as (
    select
        traffic_date,
        upper(iso_country_code_2) as iso_country_code_2,
        ad_id,
        lower(ad_name) as ad_name,
        campaign_id,
        lower(campaign_name) as campaign_name,
        lower(campaign_name) as campaign_join_key,
        false as is_free_spend,
        'facebook' as platform_source,
        'paid-social' as platform_medium,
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
                                    'campaign_id',
                                    'ad_name',
                                    'ad_id',
                                    'iso_country_code_2'
                                    ]
                                      ) }} as date_campaign_country_id
    from unioned
    group by all
)

select * from final
