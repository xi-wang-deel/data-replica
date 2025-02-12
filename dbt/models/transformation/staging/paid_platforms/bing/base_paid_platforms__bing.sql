-- base_paid_platforms__bing.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with source as (
    select * from {{ ref('stg_paid_platforms__bing_user_location_performance_daily_report') }}
),

countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

final as (
    select
        source.traffic_date,
        countries.alpha_2 as iso_country_code_2,
        source.campaign_id,
        source.num_clicks,
        source.num_impressions,
        source.cost
    from
        source
        left join countries
            on source.country_name = countries.name
)

select * from final
