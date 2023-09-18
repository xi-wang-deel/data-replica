-- stg_paid_platforms__facebook_adset_country_insights_actions

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
    )
}}

with final as (
    select
        date as traffic_date,
        adset_id as campaign_id,
        action_type as platform_action,
        value as platform_action_value
    from {{ source('facebook_ads', 'adset_insights_actions') }}
    where action_type in ('post_engagement', 'lead', 'video_view')
)

select * from final
