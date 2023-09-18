-- int_paid_platforms_facebook.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}


with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__facebook_adset_country_insights') }}
),

campaign_names as (
    select * from {{ ref('stg_paid_platforms__facebook_adset_history') }}
),

platform_actions as (
    select
        traffic_date,
        campaign_id,
        sum(case when platform_action = 'post_engagement' then platform_action_value end) as num_platform_engagements,
        sum(case when platform_action = 'lead' then platform_action_value end) as num_platform_form_submissions,
        sum(case when platform_action = 'video_views' then platform_action_value end) as num_platform_video_views
    from {{ ref('stg_paid_platforms__facebook_adset_country_insights_actions') }}
    group by 1,2
),

current_names as (
    select
        campaign_id,
        campaign_name
    from campaign_names
    qualify row_number() over (partition by campaign_name order by updated_at desc) = 1
),

platform_stats as (
    select
        campaign_stats.traffic_date,
        campaign_stats.iso_country_code_2,
        current_names.campaign_id,
        campaign_stats.campaign_name,
        campaign_stats.campaign_name as campaign_join_key,
        'facebook' as platform_source,
        'paid-social' as platform_medium,
        campaign_stats.num_clicks,
        campaign_stats.num_impressions,
        campaign_stats.cost,
        null as num_platform_engagements,
        null as num_platform_form_submissions,
        null as num_platform_video_views
    from campaign_stats
    left join current_names
        on campaign_stats.campaign_name = current_names.campaign_name
    where campaign_stats.traffic_date is not null
),

platform_actions_formatted as (
    select
        platform_actions.traffic_date,
        null as iso_country_code_2,
        platform_actions.campaign_id,
        current_names.campaign_name,
        current_names.campaign_name as campaign_join_key,
        'facebook' as platform_source,
        'paid-social' as platform_medium,
        null as num_clicks,
        null as num_impressions,
        null as cost,
        platform_actions.num_platform_engagements,
        platform_actions.num_platform_form_submissions,
        platform_actions.num_platform_video_views
    from
        platform_actions
        left join current_names
            on platform_actions.campaign_id = current_names.campaign_id
),

unioned as (
    select * from platform_stats
    union
    select * from platform_actions_formatted
),

final as (
    select
        traffic_date,
        iso_country_code_2,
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
    {{ dbt_utils.group_by(n=7) }}
)

select * from final
