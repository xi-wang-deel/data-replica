-- int_paid_platforms_quora.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__quora') }}
),

final as (
    select
        traffic_date,
        null as iso_country_code_2,
        campaign_id,
        campaign_name,
        campaign_name as campaign_join_key,
        'quora' as platform_source,
        'paid-social' as platform_medium,
        num_clicks,
        num_impressions,
        cost
    from campaign_stats
)

select * from final
