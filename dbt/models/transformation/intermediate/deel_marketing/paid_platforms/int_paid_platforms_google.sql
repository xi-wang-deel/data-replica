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

final as (
    select
        campaign_stats.traffic_date,
        geo.iso_country_code_2,
        campaign_stats.campaign_id,
        campaign_stats.campaign_name,
        campaign_stats.campaign_id::varchar as campaign_join_key,
        'google' as platform_source,
        'paid-search' as platform_medium,
        campaign_stats.num_clicks,
        campaign_stats.num_impressions,
        campaign_stats.cost
    from campaign_stats
    left join geo
        on campaign_stats.country_criterion_id = geo.country_criterion_id
)

select * from final
