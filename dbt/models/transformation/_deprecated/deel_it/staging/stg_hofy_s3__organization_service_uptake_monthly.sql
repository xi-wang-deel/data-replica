-- stg_hofy_s3__organization_service_uptake_monthly.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'mtr_organization_service_uptake_by_month') }}

),

final as (

    select
        "avg_service_uptake" as avg_service_uptake,
        "date_month"::date as date_month

    from source

)

select * from final
