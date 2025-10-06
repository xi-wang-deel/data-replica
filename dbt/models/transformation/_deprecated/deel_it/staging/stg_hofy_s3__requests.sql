-- stg_hofy_s3__requests.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_requests') }}

),

final as (

    select
        "auto_approved" as auto_approved,
        "created_at" as created_at,
        "created_by" as created_by,
        "decision_at" as decision_at,
        "decision_by" as decision_by,
        "delivery_address_country_code" as delivery_address_country_code,
        "delivery_address_country_name" as delivery_address_country_name,
        "delivery_address_id" as delivery_address_id,
        "delivery_address_is_core" as delivery_address_is_core,
        "delivery_address_region" as delivery_address_region,
        "delivery_fee_amount" as delivery_fee_amount,
        "delivery_fee_currency" as delivery_fee_currency,
        "express_delivery_fee_amount" as express_delivery_fee_amount,
        "express_delivery_fee_currency" as express_delivery_fee_currency,
        "id" as id,
        "is_manager_order" as is_manager_order,
        "note" as note,
        "organization_approved_order_sequence" as organization_approved_order_sequence,
        "organization_id" as organization_id,
        "organization_user_first_order_sequence" as organization_user_first_order_sequence,
        "public_id" as public_id,
        "residence_address_id" as residence_address_id,
        "status" as status,
        "updated_at" as updated_at,
        "updated_by" as updated_by,
        "user_approved_order_sequence" as user_approved_order_sequence,
        "user_id" as user_id,
        "was_request_fully_approved" as was_request_fully_approved,
        "was_request_fully_disapproved" as was_request_fully_disapproved,
        "was_request_partially_approved" as was_request_partially_approved

    from source

)

select * from final
