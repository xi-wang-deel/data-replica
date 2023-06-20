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

blind as (
    select * from {{ ref('int_paid_platforms_blind') }}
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

twitter as (
    select * from {{ ref('int_paid_platforms_twitter') }}
),

unioned as (
    select * from bing
    union
    select * from bench
    union
    select * from blind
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
    select * from twitter
),

final as (
    select
        {{ dbt_utils.surrogate_key(['traffic_date',
                                    'platform_source',
                                    'platform_medium',
                                    'campaign_join_key',
                                    'iso_country_code_2'
                                    ]
                                      ) }} as date_campaign_country_id,
        traffic_date,
        iso_country_code_2,
        campaign_name,
        campaign_join_key,
        platform_source,
        platform_medium,
        max(campaign_id) as campaign_id,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost
    from unioned
    {{ dbt_utils.group_by(n=7) }}
)

select * from final
