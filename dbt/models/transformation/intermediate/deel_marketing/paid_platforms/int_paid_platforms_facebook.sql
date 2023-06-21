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

current_names as (
    select
        campaign_id,
        campaign_name
    from campaign_names
    qualify row_number() over (partition by campaign_name order by updated_at desc) = 1
),

final as (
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
        campaign_stats.cost
    from campaign_stats
    left join current_names
        on campaign_stats.campaign_name = current_names.campaign_name
    where campaign_stats.traffic_date is not null
)

select * from final
