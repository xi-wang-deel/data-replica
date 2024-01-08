-- int_paid_platforms.sql

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
  ) }}

with bing as (
    select * from {{ ref('int_paid_platforms_bing') }}
),

bench as (
    select * from {{ ref('int_paid_platforms_bench') }}
),

capterra as (
    select * from {{ ref('int_paid_platforms_capterra') }}
),

google as (
    select * from {{ ref('int_paid_platforms_google') }}
),

facebook as (
    select * from {{ ref('int_paid_platforms_facebook') }}
),

linkedin as (
    select * from {{ ref('int_paid_platforms_linkedin') }}
),

peoplemanagingpeople as (
    select * from {{ ref('int_paid_platforms_peoplemanagingpeople') }}
),

quora as (
    select * from {{ ref('int_paid_platforms_quora') }}
),

tiktok as (
    select * from {{ ref('int_paid_platforms_tiktok') }}
),

manual_inputs as (
    select * from {{ ref('int_paid_platforms_manual_inputs') }}
),

mvfglobal as (
    select * from {{ ref('int_paid_platforms_mvfglobal') }}
),

unioned as (
    select * from bing
    union
    select * from bench
    union
    select * from capterra
    union
    select * from google
    union
    select * from facebook
    union
    select * from linkedin
    union
    select * from peoplemanagingpeople
    union
    select * from quora
    union
    select * from tiktok
    union
    select * from manual_inputs
    union
    select * from mvfglobal
),

aggregated as (
    select
        traffic_date,
        iso_country_code_2,
        ad_id,
        ad_name,
        lower(campaign_name) as campaign_name,
        lower(campaign_join_key) as campaign_join_key,
        platform_source,
        platform_medium,
        max(campaign_id) as campaign_id,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost,
        sum(num_platform_engagements) as num_platform_engagements,
        sum(num_platform_form_submissions) as num_platform_form_submissions,
        sum(num_platform_calculate_conversions) as num_platform_calculate_conversions,
        sum(num_platform_video_views) as num_platform_video_views,
        sum(num_platform_video_views_75) as num_platform_video_views_75
    from unioned
    {{ dbt_utils.group_by(n=8) }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date',
                                    'platform_source',
                                    'platform_medium',
                                    'campaign_join_key',
                                    'ad_name',
                                    'iso_country_code_2'
                                    ]
                                      ) }} as date_campaign_country_id,
        *
    from aggregated
)

select * from final
