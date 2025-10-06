-- stg_paid_platforms__facebook_video_views_video_p_75_watched_actions

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['bi_daily']
    )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key([
        'date',
        'ad_id'
        ]
        ) }} as unique_key,
        date as traffic_date,
        ad_id,
        'video_p_75_watched' as platform_action,
        value as platform_action_value
    from {{ source('facebook_ads', 'video_views_video_p_75_watched_actions') }}
)

select * from final
