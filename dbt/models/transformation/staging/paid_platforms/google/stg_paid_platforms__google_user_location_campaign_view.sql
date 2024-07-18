-- stg_paid_platforms__google_user_location_campaign_view.sql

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
        country_criterion_id,
        campaign_id,
        campaign_name,
        clicks as num_clicks,
        impressions as num_impressions,
        conversions as num_conversions,
        cost_micros / 1000000.0 as cost
    from {{ source('google_ads_new_api','user_location_campaign_view') }}
)

select * from final
