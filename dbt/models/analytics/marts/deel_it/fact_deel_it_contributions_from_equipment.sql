-- fact_deel_it_contributions_from_equipment.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}
with raw_contributions as (

    select *
    from {{ ref('int_deel_it_contributions_from_equipment') }}

),

-- Contract metadata and attributes
contracts as (

    select
        id as contract_id,
        sku,
        product_name,
        product_brand,
        product_category,
        parent_product_category,
        product_operating_system,
        supplier_name,
        supplier_name_top_20,
        shipment_type,
        shipment_warehouse_type,
        price_currency,
        user_country_code,
        user_country_name,
        user_region,
        is_user_country_in_core,
        organization_id,
        organization_name,
        term_and_condition_id,
        term_and_condition_name,
        bundle_type,
        customer_acquisition_channel_l1,
        billing_entity_id,
        billing_entity_name,
        billing_entity_region,
        billing_entity_country_name,
        billing_entity_default_country_name,
        billing_entity_default_country_region,
        hofy_subsidiary_id,
        hofy_subsidiary_name,
        was_ever_assigned,
        was_ever_delivered,
        initial_term
    from {{ ref('fact_deel_it_contracts') }}

),

-- Target procurement pricing data
target_procurement_price as (

    select
        purchase_contract_id,
        rental_contract_id,
        target_usd_procurement_price
    from {{ ref('int_deel_it_target_procurement_price') }}

),

-- Foreign exchange rates for currency conversion
fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate as fx_rate
    from {{ ref('int_deel_it_fx_spine') }}

),

-- Calculate COGS and margin metrics
contributions as (

    select
        raw_contributions.contract_id,
        raw_contributions.contract_item_type,
        raw_contributions.reporting_date,
        raw_contributions.rental_contract_id,
        raw_contributions.purchase_contract_id,
        raw_contributions.tcv_usd_rental,
        raw_contributions.tcv_usd_purchase,
        raw_contributions.tcv_usd_service,
        raw_contributions.tcv_usd_warranty,
        raw_contributions.tcv_usd_end_of_contract_purchase,
        raw_contributions.tcv_usd_early_rental_end,
        raw_contributions.tcv_usd_credit_note,
        raw_contributions.tcv_usd_cancellation,
        raw_contributions.tcv_usd_assembled_delivery,
        raw_contributions.tcv_usd_packaging,
        raw_contributions.tcv_discount_usd,
        raw_contributions.tcv_usd,
        raw_contributions.cogs_usd_procurement_amount,
        raw_contributions.cogs_usd_expected_residual_value,
        raw_contributions.cogs_usd_npv_residual_value,
        raw_contributions.cogs_usd_end_of_contract_purchase_cost,
        raw_contributions.cogs_usd_avg_other_cost,
        raw_contributions.cogs_usd_clearance_cost,
        raw_contributions.cogs_usd_financing_cost,
        raw_contributions.cogs_usd_service_cost,
        raw_contributions.cogs_usd_warranty_cost,
        raw_contributions.cogs_usd_laptop_config_cost,
        raw_contributions.cogs_usd_other,
        raw_contributions.cogs_usd_custom_sourcing,
        raw_contributions.cogs_usd_express_shipping,
        raw_contributions.cogs_usd_custom_shipping,
        raw_contributions.cogs_usd_redistribution_fee,
        raw_contributions.cogs_usd_repair,
        raw_contributions.cogs_usd_replacement,
        (
            raw_contributions.cogs_usd_procurement_amount
            - raw_contributions.cogs_usd_npv_residual_value
            + raw_contributions.cogs_usd_end_of_contract_purchase_cost
            + raw_contributions.cogs_usd_laptop_config_cost
            + raw_contributions.cogs_usd_other
            + raw_contributions.cogs_usd_custom_sourcing
            + raw_contributions.cogs_usd_express_shipping
            + raw_contributions.cogs_usd_custom_shipping
            + raw_contributions.cogs_usd_redistribution_fee
            + raw_contributions.cogs_usd_repair
            + raw_contributions.cogs_usd_replacement
        ) as cogs_cm1_usd,
        (
            raw_contributions.tcv_usd
            + raw_contributions.cogs_usd_procurement_amount
            - raw_contributions.cogs_usd_npv_residual_value
            + raw_contributions.cogs_usd_end_of_contract_purchase_cost
            + raw_contributions.cogs_usd_laptop_config_cost
            + raw_contributions.cogs_usd_other
            + raw_contributions.cogs_usd_custom_sourcing
            + raw_contributions.cogs_usd_express_shipping
            + raw_contributions.cogs_usd_custom_shipping
            + raw_contributions.cogs_usd_redistribution_fee
            + raw_contributions.cogs_usd_repair
            + raw_contributions.cogs_usd_replacement
        ) as cm1_margin_usd,
        div0((
            raw_contributions.tcv_usd
            + raw_contributions.cogs_usd_procurement_amount
            - raw_contributions.cogs_usd_npv_residual_value
            + raw_contributions.cogs_usd_end_of_contract_purchase_cost
            + raw_contributions.cogs_usd_laptop_config_cost
            + raw_contributions.cogs_usd_other
            + raw_contributions.cogs_usd_custom_sourcing
            + raw_contributions.cogs_usd_express_shipping
            + raw_contributions.cogs_usd_custom_shipping
            + raw_contributions.cogs_usd_redistribution_fee
            + raw_contributions.cogs_usd_repair
            + raw_contributions.cogs_usd_replacement
        ), raw_contributions.tcv_usd) as cm1_margin_percent
    from raw_contributions
    where
        raw_contributions.cogs_usd_procurement_amount is not null
        and raw_contributions.tcv_usd > 0
        and raw_contributions.reporting_date < (
            select lv.last_valid_date
            from {{ ref('int_deel_it_last_valid_margin_date') }} as lv
        )

),

-- Combine contract metadata with contribution metrics
contract_contributions as (

    select
        contributions.contract_id,
        contributions.contract_item_type,
        contributions.reporting_date,
        contributions.rental_contract_id,
        contributions.purchase_contract_id,
        contracts.sku,
        contracts.product_name,
        contracts.product_brand,
        contracts.product_category,
        contracts.parent_product_category,
        contracts.product_operating_system,
        contracts.supplier_name,
        contracts.supplier_name_top_20,
        contracts.shipment_type,
        contracts.shipment_warehouse_type,
        contracts.organization_id,
        contracts.organization_name,
        contracts.term_and_condition_id,
        contracts.term_and_condition_name,
        contracts.bundle_type,
        contracts.initial_term,
        contracts.customer_acquisition_channel_l1,
        contracts.price_currency,
        contracts.user_country_code,
        contracts.user_country_name,
        contracts.user_region,
        contracts.is_user_country_in_core,
        (
            coalesce(contracts.user_country_code = 'US', false)
        ) as is_user_in_usa,
        contracts.was_ever_assigned,
        contracts.was_ever_delivered,
        contracts.billing_entity_id,
        contracts.billing_entity_name,
        contracts.billing_entity_region,
        contracts.billing_entity_country_name,
        contracts.billing_entity_default_country_name,
        contracts.billing_entity_default_country_region,
        contracts.hofy_subsidiary_id,
        contracts.hofy_subsidiary_name,
        target_procurement_price.target_usd_procurement_price,
        contributions.tcv_usd_rental,
        contributions.tcv_usd_purchase,
        contributions.tcv_usd_service,
        contributions.tcv_usd_warranty,
        contributions.tcv_usd_end_of_contract_purchase,
        contributions.tcv_usd_early_rental_end,
        contributions.tcv_usd_credit_note,
        contributions.tcv_usd_cancellation,
        contributions.tcv_usd_assembled_delivery,
        contributions.tcv_usd_packaging,
        contributions.tcv_discount_usd,
        contributions.tcv_usd,
        contributions.cogs_usd_procurement_amount,
        contributions.cogs_usd_expected_residual_value,
        contributions.cogs_usd_npv_residual_value,
        contributions.cogs_usd_end_of_contract_purchase_cost,
        contributions.cogs_usd_avg_other_cost,
        contributions.cogs_usd_clearance_cost,
        contributions.cogs_usd_financing_cost,
        contributions.cogs_usd_service_cost,
        contributions.cogs_usd_warranty_cost,
        contributions.cogs_usd_laptop_config_cost,
        contributions.cogs_usd_other,
        contributions.cogs_usd_custom_sourcing,
        contributions.cogs_usd_express_shipping,
        contributions.cogs_usd_custom_shipping,
        contributions.cogs_usd_redistribution_fee,
        contributions.cogs_usd_repair,
        contributions.cogs_usd_replacement,
        contributions.cogs_cm1_usd,
        contributions.cm1_margin_usd,
        (
            contributions.cm1_margin_usd
            * fx_rates_usd_to_gbp.fx_rate
        ) as cm1_margin_gbp,
        contributions.cm1_margin_percent
    from contributions
        left join contracts
            on contributions.contract_id = contracts.contract_id
        left join target_procurement_price
            on
                contributions.rental_contract_id = target_procurement_price.rental_contract_id
                or contributions.purchase_contract_id = target_procurement_price.purchase_contract_id
        left join fx_rates as fx_rates_usd_to_gbp
            on
                contributions.reporting_date = fx_rates_usd_to_gbp.apply_on
                and fx_rates_usd_to_gbp.from_currency = 'USD'
                and fx_rates_usd_to_gbp.to_currency = 'GBP'


),


final as (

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
    from contract_contributions

)

select * from final
