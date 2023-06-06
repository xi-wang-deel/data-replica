-- stg_paid_platforms__google_geo_target.sql

{{ config(
    materialized = 'view',
    schema = 'marketing',
    tags = ['google']
  )
}}

with source as (
    select * from {{ source('google_ads_new_api','geo_target') }}
),

renamed as (
    select
        id as country_criterion_id,
        country_code as iso_country_code_2
    from source
)

select * from renamed
