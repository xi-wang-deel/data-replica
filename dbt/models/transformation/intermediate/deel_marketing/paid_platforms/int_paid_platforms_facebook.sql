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
        *,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_video_views
    from {{ ref('stg_paid_platforms__facebook_adset_country_insights') }}
    where traffic_date < '2022-10-01'
),

ad_actions as (
    select
        traffic_date,
        ad_id,
        sum(case when platform_action = 'post_engagement' then platform_action_value end) as num_platform_engagements,
        sum(case when platform_action = 'lead' then platform_action_value end) as num_platform_form_submissions,
        sum(case when platform_action = 'video_view' then platform_action_value end) as num_platform_video_views
    from {{ ref('stg_paid_platforms__facebook_ad_country_insights_actions') }}
    where traffic_date >= '2022-10-01'
    group by 1,2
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

ads_renamed as (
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
        null as num_platform_video_views
    from ads_raw
),

ad_stats_actions as (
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
        ad_actions.num_platform_video_views
    from
        ad_actions
        left join current_names
            on ad_actions.ad_id = current_names.ad_id
        left join current_campaigns
            on ad_actions.ad_id = current_campaigns.ad_id
),

unioned as (
    select * from ads_renamed
    union
    select * from ad_stats_actions
    union
    select * from campaigns_raw
),

final as (
    select
        traffic_date,
        iso_country_code_2,
        ad_id,
        ad_name,
        campaign_id,
        campaign_name,
        campaign_name as campaign_join_key,
        'facebook' as platform_source,
        'paid-social' as platform_medium,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost,
        sum(num_platform_engagements) as num_platform_engagements,
        sum(num_platform_form_submissions) as num_platform_form_submissions,
        sum(num_platform_video_views) as num_platform_video_views
    from unioned
    {{ dbt_utils.group_by(n=9) }}
)

select * from final
