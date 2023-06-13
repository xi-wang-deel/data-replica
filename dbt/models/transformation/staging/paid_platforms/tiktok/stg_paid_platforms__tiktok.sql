-- stg_paid_platforms__tiktok.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        stat_time_day as traffic_date,
        adgroup_name as campaign_name,
        adgroup_id as campaign_id,
        clicks as num_clicks,
        impressions as num_impressions,
        stat_cost as cost
    from
        {{ source('funnel__nig9bo63rtl_nmjzfyy', 'tiktok') }}
)

select * from final
