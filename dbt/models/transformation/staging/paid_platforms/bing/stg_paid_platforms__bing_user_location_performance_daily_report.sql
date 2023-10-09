-- stg_paid_platforms__facebook_adset_country_insights

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
    )
}}

with final as (
    select
        date as traffic_date,
        country as country_name,
        campaign_id,
        clicks as num_clicks,
        impressions as num_impressions,
        spend as cost
    from {{ source('bing_ads', 'user_location_performance_daily_report') }}
)

select * from final


