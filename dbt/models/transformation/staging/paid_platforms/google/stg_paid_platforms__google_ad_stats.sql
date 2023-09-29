-- stg_paid_platforms__google_ad_stats.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        date as traffic_date,
        ad_id,
        campaign_id,
        video_views as num_platform_video_views
    from {{ source('google_ads_new_api','ad_stats') }}
)

select * from final
