-- int_paid_platforms_blind.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('base_paid_platforms__blind_reports') }}
),

final as (
    select
        traffic_date,
        iso_country_code_2,
        null as campaign_id,
        campaign_name,
        campaign_name as campaign_join_key,
        'blind-ads' as platform_source,
        'paid-social' as platform_medium,
        num_clicks,
        num_impressions,
        cost
    from campaign_stats
)

select * from final
