-- stg_paid_platforms__google_video_views.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        _fivetran_id as fivetran_id,
        date as traffic_date,
        campaign_id,
        campaign_name,
        video_views as num_platform_video_views,
        round(video_views * video_quartile_p_75_rate) as num_platform_video_views_75
    from {{ source('google_ads_new_api', 'video_views') }}
)

select * from final
