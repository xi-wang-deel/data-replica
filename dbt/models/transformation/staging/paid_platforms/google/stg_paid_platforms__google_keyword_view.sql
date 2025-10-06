-- stg_paid_platforms__google_keyword_view.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        _fivetran_id as fivetran_id,
        date as traffic_date,
        keyword_text as keyword,
        campaign_id,
        cast(ad_group_id as varchar) as ad_group_id,
        clicks as num_clicks,
        impressions as num_impressions,
        cost_micros / 1000000 as cost
    from {{ source('google_ads_new_api','keyword_view') }}
)

select * from final
