-- stg_paid_platforms__twitter_ads_line_item_report.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        date::date as traffic_date,
        line_item_id as campaign_id,
        clicks as num_clicks,
        impressions as num_impressions,
        billed_charge_local_micro / 1000000.0 as cost
    from {{ source('twitter_ads','line_item_report') }}
)

select * from final
