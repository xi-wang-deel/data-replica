-- stg_hofy_s3__product_hardware_policies.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_product_hardware_policies') }}

),

final as (

    select
        "hardware_policy_id" as hardware_policy_id,
        "hardware_policy_name" as hardware_policy_name,
        "id" as id,
        "is_refurbished" as is_refurbished,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "parent_product_category" as parent_product_category,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_id" as product_id,
        "product_name" as product_name,
        "product_tier" as product_tier

    from source

)

select * from final
