-- stg_paid_platforms__google_geo_target.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as country_criterion_id,
        country_code as iso_country_code_2
    from {{ source('google_ads_new_api','geo_target') }}
)

select * from final
