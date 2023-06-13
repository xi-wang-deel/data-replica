-- int_paid_platforms_tiktok.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__tiktok') }}
),

final as (
    select
        traffic_date,
        null as iso_country_code_2,
        campaign_id,
        campaign_name,
        'tiktok' as platform_source,
        'paid-social' as platform_medium,
        num_clicks,
        num_impressions,
        cost
    from campaign_stats
)

select * from final
