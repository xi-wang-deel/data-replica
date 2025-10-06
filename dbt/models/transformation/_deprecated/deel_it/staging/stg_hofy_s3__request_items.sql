-- stg_hofy_s3__request_items.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_request_items') }}

),

final as (

    select
        "acquisition_type" as acquisition_type,
        "assignment_id" as assignment_id,
        "budget_amount" as budget_amount,
        "budget_currency" as budget_currency,
        "created_at" as created_at,
        "created_by" as created_by,
        "express_delivery_requested" as express_delivery_requested,
        "id" as id,
        "is_approved" as is_approved,
        "order_id" as order_id,
        "payment_schema" as payment_schema,
        "rental_term" as rental_term,
        "service_bundle_id" as service_bundle_id,
        "service_payment_schema" as service_payment_schema,
        "status" as status,
        "status_updated_at" as status_updated_at,
        "updated_at" as updated_at,
        "updated_by" as updated_by,
        "variant_id" as variant_id,
        "warranty_bundle_id" as warranty_bundle_id,
        "warranty_payment_schema" as warranty_payment_schema,
        "was_request_fully_approved" as was_request_fully_approved,
        "was_request_fully_disapproved" as was_request_fully_disapproved,
        "was_request_partially_approved" as was_request_partially_approved

    from source

)

select * from final
