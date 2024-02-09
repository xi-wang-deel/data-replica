-- stg_paid_platforms__mountain_campaign_group.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        try_to_date(day, 'MM-DD-YYYY') as traffic_date,
        id as campaign_id,
        regexp_replace(visits, '[^0-9_]') as num_clicks,
        regexp_replace(impressions, '[^0-9_]') as num_impressions,
        replace(spend, '$', '')::float as cost
    from {{ source('mountain', 'campaign_group') }}
)

select * from final
