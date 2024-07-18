-- stg_paid_platforms__bing_user_location_performance_daily_report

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
