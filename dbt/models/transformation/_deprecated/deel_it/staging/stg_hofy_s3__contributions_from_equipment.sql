-- stg_hofy_s3__contributions_from_equipment.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_contributions_from_equipment') }}

),

final as (

    select
        "billing_entity_country_name" as billing_entity_country_name,
        "billing_entity_default_country_name" as billing_entity_default_country_name,
        "billing_entity_default_country_region" as billing_entity_default_country_region,
        "billing_entity_id" as billing_entity_id,
        "billing_entity_name" as billing_entity_name,
        "billing_entity_region" as billing_entity_region,
        "bundle_type" as bundle_type,
        "cm1_margin_gbp" as cm1_margin_gbp,
        "cm1_margin_percent" as cm1_margin_percent,
        "cm1_margin_usd" as cm1_margin_usd,
        "cogs_cm1_usd" as cogs_cm1_usd,
        "cogs_usd_avg_other_cost" as cogs_usd_avg_other_cost,
        "cogs_usd_clearance_cost" as cogs_usd_clearance_cost,
        "cogs_usd_custom_shipping" as cogs_usd_custom_shipping,
        "cogs_usd_custom_sourcing" as cogs_usd_custom_sourcing,
        "cogs_usd_end_of_contract_purchase_cost" as cogs_usd_end_of_contract_purchase_cost,
        "cogs_usd_expected_residual_value" as cogs_usd_expected_residual_value,
        "cogs_usd_express_shipping" as cogs_usd_express_shipping,
        "cogs_usd_financing_cost" as cogs_usd_financing_cost,
        "cogs_usd_laptop_config_cost" as cogs_usd_laptop_config_cost,
        "cogs_usd_npv_residual_value" as cogs_usd_npv_residual_value,
        "cogs_usd_other" as cogs_usd_other,
        "cogs_usd_procurement_amount" as cogs_usd_procurement_amount,
        "cogs_usd_redistribution_fee" as cogs_usd_redistribution_fee,
        "cogs_usd_repair" as cogs_usd_repair,
        "cogs_usd_replacement" as cogs_usd_replacement,
        "cogs_usd_service_cost" as cogs_usd_service_cost,
        "cogs_usd_warranty_cost" as cogs_usd_warranty_cost,
        "contract_id" as contract_id,
        "contract_item_type" as contract_item_type,
        "customer_acquisition_channel_l1" as customer_acquisition_channel_l1,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "initial_term" as initial_term,
        "is_user_country_in_core" as is_user_country_in_core,
        "is_user_in_usa" as is_user_in_usa,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "parent_product_category" as parent_product_category,
        "price_currency" as price_currency,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_name" as product_name,
        "product_operating_system" as product_operating_system,
        "purchase_contract_id" as purchase_contract_id,
        "rental_contract_id" as rental_contract_id,
        "reporting_date" as reporting_date,
        "shipment_type" as shipment_type,
        "shipment_warehouse_type" as shipment_warehouse_type,
        "sku" as sku,
        "supplier_name" as supplier_name,
        "supplier_name_top_20" as supplier_name_top_20,
        "target_usd_procurement_price" as target_usd_procurement_price,
        "tcv_discount_usd" as tcv_discount_usd,
        "tcv_usd" as tcv_usd,
        "tcv_usd_assembled_delivery" as tcv_usd_assembled_delivery,
        "tcv_usd_cancellation" as tcv_usd_cancellation,
        "tcv_usd_credit_note" as tcv_usd_credit_note,
        "tcv_usd_early_rental_end" as tcv_usd_early_rental_end,
        "tcv_usd_end_of_contract_purchase" as tcv_usd_end_of_contract_purchase,
        "tcv_usd_packaging" as tcv_usd_packaging,
        "tcv_usd_purchase" as tcv_usd_purchase,
        "tcv_usd_rental" as tcv_usd_rental,
        "tcv_usd_service" as tcv_usd_service,
        "tcv_usd_warranty" as tcv_usd_warranty,
        "term_and_condition_id" as term_and_condition_id,
        "term_and_condition_name" as term_and_condition_name,
        "user_country_code" as user_country_code,
        "user_country_name" as user_country_name,
        "user_region" as user_region,
        "was_ever_assigned" as was_ever_assigned,
        "was_ever_delivered" as was_ever_delivered

    from source

)

select * from final
