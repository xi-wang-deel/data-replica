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

stackadapt as (
    select * from {{ ref('int_paid_platforms_stackadapt') }}
),

salesforce_campaigns as (
    select * from {{ ref('int_paid_platforms_salesforce_campaigns') }}
),

category_mapping as (
    select * from {{ ref('business_unit_campaign_category_mapping') }}
),

unioned as (
    select * from bing
    union all
    select * from bench
    union all
    select * from capterra
    union all
    select * from google
    union all
    select * from facebook
    union all
    select * from linkedin
    union all
    select * from peoplemanagingpeople
    union all
    select * from quora
    union all
    select * from tiktok
    union all
    select * from manual_inputs
    union all
    select * from mvfglobal
    union all
    select * from stackadapt
    union all
    select * from salesforce_campaigns
),

aggregated as (
    select
        traffic_date,
        upper(iso_country_code_2) as iso_country_code_2,
        ad_name,
        lower(iff(contains(ad_name, '_'), split_part(ad_name, '_', 2), null)) as ad_category,
        lower(campaign_name) as campaign_name,
        lower(campaign_join_key) as campaign_join_key,
        is_free_spend,
        platform_source,
        platform_medium,
        budget_team,
        max(campaign_id) as campaign_id,
        sum(num_clicks) as num_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost,
        sum(num_platform_engagements) as num_platform_engagements,
        sum(num_platform_form_submissions) as num_platform_form_submissions,
        sum(num_platform_calculate_conversions) as num_platform_calculate_conversions,
        sum(num_platform_video_views) as num_platform_video_views,
        sum(num_platform_video_views_75) as num_platform_video_views_75,
        sum(num_attendees) as num_attendees,
        sum(num_events) as num_events,
        sum(num_downloads) as num_downloads
    from unioned
    group by all
),

with_products as (
    select
        a.* exclude(ad_category),
        coalesce(cm.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(cm.primary_product_code, 'no_primary_product_attributed') as primary_product_code
    from aggregated as a
        left join category_mapping as cm
            on a.ad_category = cm.domain_product_name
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
    from with_products
)

select * from final
