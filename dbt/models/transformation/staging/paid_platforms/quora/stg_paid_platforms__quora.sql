-- stg_paid_platforms__quora.sql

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
        ad_name,
        ad_set_id as campaign_id,
        ad_set_name as campaign_name,
        clicks as num_clicks,
        impressions as num_impressions,
        cost
    from
        {{ source('funnel__nig9bo63rtl_nmjzfyy', 'quora') }}
)

select * from final
