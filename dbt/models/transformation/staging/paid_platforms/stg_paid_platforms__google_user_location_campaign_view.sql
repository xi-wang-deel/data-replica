-- stg_paid_platforms__google_user_location_campaign_view.sql

{{ config(
    materialized = 'view',
    schema = 'marketing',
    tags = ['google']
  )
}}

with source as (
    select * from {{ source('google_ads_new_api','user_location_campaign_view') }}
),

renamed as (
    select
        date as traffic_date,
        country_criterion_id,
        campaign_id,
        campaign_name,
        clicks as num_clicks,
        impressions as num_impressions,
        cost_micros / 1000000.0 as cost
    from source
)

select * from renamed
