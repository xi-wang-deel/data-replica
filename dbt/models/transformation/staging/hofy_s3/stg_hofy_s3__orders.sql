-- stg_hofy_s3__orders.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy']
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_orders') }}

),

final as (

    select
        "delivery_address_id" as delivery_address_id,
        "delivery_fee_amount" as delivery_fee_amount,
        "delivery_fee_currency" as delivery_fee_currency,
        "express_delivery_fee_amount" as express_delivery_fee_amount,
        "express_delivery_fee_currency" as express_delivery_fee_currency,
        "is_manager_order" as is_manager_order,
        "issue_count" as issue_count,
        "order_id" as order_id,
        "ordered_at" as ordered_at,
        "residence_address_id" as residence_address_id,
        "to_country_is_core" as to_country_is_core,
        "to_country_region" as to_country_region,
        "user_id" as user_id,
        "was_happy_order" as was_happy_order,
        "was_nenc" as was_nenc,
        "was_otif" as was_otif,
        "was_request_fully_approved" as was_request_fully_approved,
        "was_request_partially_approved" as was_request_partially_approved

    from source

)

select * from final
