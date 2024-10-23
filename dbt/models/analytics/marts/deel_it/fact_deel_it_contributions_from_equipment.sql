-- fact_deel_it_contributions_from_equipment.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        billing_entity_id,
        contract_id,
        hofy_subsidiary_id,
        organization_id,
        purchase_contract_id,
        rental_contract_id,
        term_and_condition_id,

        -- strings
        billing_entity_country_name,
        billing_entity_default_country_name,
        billing_entity_default_country_region,
        billing_entity_name,
        billing_entity_region,
        bundle_type,
        contract_item_type,
        customer_acquisition_channel_l1,
        hofy_subsidiary_name,
        organization_name,
        parent_product_category,
        price_currency,
        product_brand,
        product_category,
        product_name,
        product_operating_system,
        shipment_type,
        shipment_warehouse_type,
        sku,
        supplier_name,
        supplier_name_top_20,
        term_and_condition_name,
        user_country_code,
        user_country_name,
        user_region,

        -- numerics
        initial_term,
        cm1_margin_gbp,
        cm1_margin_percent,
        cm1_margin_usd,
        cogs_cm1_usd,
        cogs_usd_avg_other_cost,
        cogs_usd_clearance_cost,
        cogs_usd_custom_shipping,
        cogs_usd_custom_sourcing,
        cogs_usd_end_of_contract_purchase_cost,
        cogs_usd_expected_residual_value,
        cogs_usd_express_shipping,
        cogs_usd_financing_cost,
        cogs_usd_laptop_config_cost,
        cogs_usd_npv_residual_value,
        cogs_usd_other,
        cogs_usd_procurement_amount,
        cogs_usd_redistribution_fee,
        cogs_usd_repair,
        cogs_usd_replacement,
        cogs_usd_service_cost,
        cogs_usd_warranty_cost,
        target_usd_procurement_price,
        tcv_discount_usd,
        tcv_usd,
        tcv_usd_assembled_delivery,
        tcv_usd_cancellation,
        tcv_usd_credit_note,
        tcv_usd_early_rental_end,
        tcv_usd_end_of_contract_purchase,
        tcv_usd_packaging,
        tcv_usd_purchase,
        tcv_usd_rental,
        tcv_usd_service,
        tcv_usd_warranty,

        -- booleans
        is_user_country_in_core,
        is_user_in_usa,
        was_ever_assigned,
        was_ever_delivered,

        -- dates
        reporting_date

    from {{ ref('stg_hofy_s3__contributions_from_equipment') }}

)

select * from final
