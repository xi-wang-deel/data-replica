-- stg_hofy_s3__deliveries.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_deliveries') }}

),

final as (

    select
        "assignment_exception" as assignment_exception,
        "assignment_id" as assignment_id,
        "assignment_notes" as assignment_notes,
        "assignment_public_id" as assignment_public_id,
        "assignment_status" as assignment_status,
        "calendar_days_since_order" as calendar_days_since_order,
        "configuration_status" as configuration_status,
        "configured_at" as configured_at,
        "contract_id" as contract_id,
        "days_from_order_date_to_with_courier_on" as days_from_order_date_to_with_courier_on,
        "delivered_on" as delivered_on,
        "delivery_elapsed_working_days" as delivery_elapsed_working_days,
        "delivery_pending_at"::timestamp as delivery_pending_at,
        "employee_start_date" as employee_start_date,
        "express_delivery_requested" as express_delivery_requested,
        "is_backorder" as is_backorder,
        "is_fully_stocked_line" as is_fully_stocked_line,
        "is_loaner" as is_loaner,
        "is_main_hofy_warehouse" as is_main_hofy_warehouse,
        "is_redistribution" as is_redistribution,
        "is_replacement" as is_replacement,
        "item_id" as item_id,
        "item_ownership" as item_ownership,
        "latest_delivery_on" as latest_delivery_on,
        "manufacturer_part_code" as manufacturer_part_code,
        "order_date" as order_date,
        "order_id" as order_id,
        "organization_approved_order_sequence" as organization_approved_order_sequence,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "organization_user_first_order_sequence" as organization_user_first_order_sequence,
        "partner_organization_id" as partner_organization_id,
        "product_category" as product_category,
        "product_id" as product_id,
        "product_name" as product_name,
        "rental_contract_id" as rental_contract_id,
        "shipment_id" as shipment_id,
        "shipment_public_id" as shipment_public_id,
        "shipment_status" as shipment_status,
        "shipment_type" as shipment_type,
        "sku" as sku,
        "sla_target_date" as sla_target_date,
        "supplier_name" as supplier_name,
        "to_country" as to_country,
        "to_country_is_core" as to_country_is_core,
        "to_country_name" as to_country_name,
        "tracking_link" as tracking_link,
        "update_otd_reason" as update_otd_reason,
        "user_approved_order_sequence" as user_approved_order_sequence,
        "user_id" as user_id,
        "valuation_initial_cost_amount_gbp" as valuation_initial_cost_amount_gbp,
        "variant_id" as variant_id,
        "warehouse_country_code" as warehouse_country_code,
        "warehouse_id" as warehouse_id,
        "was_advance_notice" as was_advance_notice,
        "was_customer_promise" as was_customer_promise,
        "was_delivered_before_start" as was_delivered_before_start,
        "was_new_starter_delivery" as was_new_starter_delivery,
        "was_not_in_stock" as was_not_in_stock,
        "was_on_time_delivery" as was_on_time_delivery,
        "was_valid_otd_assignment" as was_valid_otd_assignment,
        "with_courier_on" as with_courier_on

    from source

)

select * from final
