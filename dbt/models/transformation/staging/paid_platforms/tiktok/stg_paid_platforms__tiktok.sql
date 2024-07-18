-- stg_paid_platforms__tiktok.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'stat_time_day',
            'ad_id',
            'ad_name',
            'adgroup_id',
            'adgroup_name'
            ]
        ) }} as unique_key,
        stat_time_day as traffic_date,
        ad_id,
        ad_name,
        adgroup_id as campaign_id,
        adgroup_name as campaign_name,
        clicks as num_clicks,
        impressions as num_impressions,
        stat_cost as cost,
        anchor_clicks + duet_clicks + likes + clicks_on_music_disc + paid_comments + paid_follows
        + paid_shares + stitch_clicks as num_platform_engagements,
        video_total_play as num_platform_video_views,
        video_play_third_quartile as num_platform_video_views_75
    from
        {{ source('funnel__nig9bo63rtl_nmjzfyy', 'tiktok') }}
)

select * from final
