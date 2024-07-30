-- base_paid_platforms__capterra.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with source as (
    select * from {{ ref('stg_paid_platforms__capterra') }}
),

countries as (
    select * from {{ ref('countries') }}
),

final as (
    select
        source.traffic_date,
        countries.alpha_2 as iso_country_code_2,
        source.campaign_name,
        source.ad_name,
        source.num_clicks,
        source.num_impressions,
        source.cost
    from
        source
        left join countries
            on source.country_name = countries.name
)

select * from final
