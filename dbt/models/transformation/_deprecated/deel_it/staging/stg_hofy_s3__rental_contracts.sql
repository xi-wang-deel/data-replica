-- stg_hofy_s3__rental_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_rental_contracts') }}

),

final as (

    select
        "active_on" as active_on,
        "base_price_amount" as base_price_amount,
        "billing_end_date" as billing_end_date,
        "billing_entity_id" as billing_entity_id,
        "billing_entity_name" as billing_entity_name,
        "billing_start_date" as billing_start_date,
        "bundle_type" as bundle_type,
        "cancellation_discount" as cancellation_discount,
        "contract_created_at" as contract_created_at,
        "contract_created_date" as contract_created_date,
        "contract_id" as contract_id,
        "contract_public_id" as contract_public_id,
        "contract_type" as contract_type,
        "country_multiplier" as country_multiplier,
        "created_date" as created_date,
        "custom_discount" as custom_discount,
        "discount_reason" as discount_reason,
        "end_of_contract_cancellation_fee_amount" as end_of_contract_cancellation_fee_amount,
        "end_of_contract_purchase_fee_amount" as end_of_contract_purchase_fee_amount,
        "ended_on" as ended_on,
        "expected_early_cancellation_fee" as expected_early_cancellation_fee,
        "expected_end_of_contract_purchase_price" as expected_end_of_contract_purchase_price,
        "expected_ended_on" as expected_ended_on,
        "fx_rate_to_eur" as fx_rate_to_eur,
        "fx_rate_to_gbp" as fx_rate_to_gbp,
        "fx_rate_to_usd" as fx_rate_to_usd,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "id" as id,
        "initial_rental_term" as initial_rental_term,
        "is_main" as is_main,
        "is_rental_contract_root" as is_rental_contract_root,
        "item_id" as item_id,
        "latest_assignment_id" as latest_assignment_id,
        "latest_assignment_is_loaner" as latest_assignment_is_loaner,
        "latest_assignment_is_replacement" as latest_assignment_is_replacement,
        "latest_assignment_item_id" as latest_assignment_item_id,
        "latest_assignment_item_ownership" as latest_assignment_item_ownership,
        "latest_assignment_item_serial_number" as latest_assignment_item_serial_number,
        "latest_assignment_status" as latest_assignment_status,
        "latest_assignment_user_id" as latest_assignment_user_id,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "original_rental_contract_id" as original_rental_contract_id,
        "parent_product_category" as parent_product_category,
        "payment_schema" as payment_schema,
        "payment_schema_discount" as payment_schema_discount,
        "pending_on" as pending_on,
        "price_amount" as price_amount,
        "price_currency" as price_currency,
        "procurement_amount" as procurement_amount,
        "procurement_currency" as procurement_currency,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_name" as product_name,
        "remaining_months" as remaining_months,
        "rental_length" as rental_length,
        "resell_price_amount" as resell_price_amount,
        "resell_price_currency" as resell_price_currency,
        "rollover_price" as rollover_price,
        "rollover_price_currency" as rollover_price_currency,
        "sku" as sku,
        "status" as status,
        "store_and_reuse_fee_amount" as store_and_reuse_fee_amount,
        "store_and_reuse_is_child" as store_and_reuse_is_child,
        "store_and_reuse_status" as store_and_reuse_status,
        "storefront_fee" as storefront_fee,
        "terms_and_conditions_name" as terms_and_conditions_name,
        "unit_price_amount" as unit_price_amount,
        "user_country_code" as user_country_code,
        "user_country_name" as user_country_name,
        "user_region" as user_region,
        "user_region_is_core" as user_region_is_core,
        "variant_id" as variant_id,
        "variant_style" as variant_style,
        "was_ended_early" as was_ended_early

    from source

)

select * from final
