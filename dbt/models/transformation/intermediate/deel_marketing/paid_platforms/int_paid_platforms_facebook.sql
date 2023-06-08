-- int_paid_platforms_google

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['google']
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
        'facebook' as platform_source,
        'paid-social' as platform_medium,
        sum(campaign_stats.num_clicks) as num_clicks,
        sum(campaign_stats.num_impressions) as num_impressions,
        sum(campaign_stats.cost) as cost
    from campaign_stats
    left join current_names
        on campaign_stats.campaign_name = current_names.campaign_name
    {{ dbt_utils.group_by(n=4) }}
)

select * from final
