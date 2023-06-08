-- int_paid_platforms_google

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['google']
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
        'google' as platform_source,
        'paid-search' as platform_medium,
        sum(campaign_stats.num_clicks) as num_clicks,
        sum(campaign_stats.num_impressions) as num_impressions,
        sum(campaign_stats.cost) as cost
    from campaign_stats
    left join geo
        on campaign_stats.country_criterion_id = geo.country_criterion_id
    {{ dbt_utils.group_by(n=4) }}
)

select * from final
