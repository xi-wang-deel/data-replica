-- stg_paid_platforms__bing_keyword_performance_daily_report.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        date as traffic_date,
        keyword_id,
        campaign_id,
        clicks as num_clicks,
        impressions as num_impressions,
        spend as cost
    from {{ source('bing_ads', 'keyword_performance_daily_report') }}
)

select * from final
