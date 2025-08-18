-- base_paid_platforms__blind_reports.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    enabled = False
  )
}}

with source as (
    select * from {{ ref('stg_paid_platforms__blind_reports') }}
),

countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

final as (
    select
        source.unique_key,
        source.traffic_date,
        countries.alpha_2 as iso_country_code_2,
        source.campaign_name,
        source.num_clicks,
        source.num_impressions,
        source.cost
    from
        source
        inner join countries
            on source.country_name = countries.name
)

select * from final
