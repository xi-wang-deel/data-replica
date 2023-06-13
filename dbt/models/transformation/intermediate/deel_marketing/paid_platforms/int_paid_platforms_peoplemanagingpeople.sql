-- int_paid_platforms_peoplemanagingpeople.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
  ) }}

with campaign_stats as (
    select * from {{ ref('stg_paid_platforms__peoplemanagingpeople') }}
),

final as (
    select
        traffic_date,
        null as iso_country_code_2,
        null as campaign_id,
        campaign_name,
        'peoplemanagingpeople' as platform_source,
        'paid-listicles' as platform_medium,
        num_clicks,
        num_impressions,
        cost
    from campaign_stats
)

select * from final
