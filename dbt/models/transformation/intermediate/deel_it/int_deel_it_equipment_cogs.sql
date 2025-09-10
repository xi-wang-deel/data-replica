-- int_deel_it_equipment_cogs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

-- Average other costs by product category
other_costs as (

    select
        product_category,
        avg_other_cost_usd
    from {{ ref('stg_seeds__deel_it_other_costs') }}

),

-- Rental contracts with margin COGS applicability
rental_contracts as (

    select
        id,
        contract_id,
        variant_id,
        created_at as cogs_incurred_date,
        rental_length,
        country_multiplier,
        contract_type
    from {{ ref('int_deel_it_rental_contracts') }}
    where is_margin_cogs_applicable

),

-- Purchase contracts excluding cancelled and Hofy internal
purchase_contracts as (

    select
        id,
        contract_id,
        variant_id,
        pending_on as cogs_incurred_date
    from {{ ref('int_deel_it_purchase_contracts') }}
    where
        status != 'cancelled'
        and organization_id != '73881eed-8e2c-4ea2-b239-d27f54c4e5fc' -- Filter out Hofy

),

-- Combine rental and purchase contracts
contract_items as (

    select
        contract_id,
        contract_type as cogs_contract_type,
        id as rental_contract_id,
        null as purchase_contract_id,
        variant_id,
        cogs_incurred_date
    from rental_contracts
    union distinct
    select
        contract_id,
        'purchase' as cogs_contract_type,
        null as rental_contract_id,
        id as purchase_contract_id,
        variant_id,
        cogs_incurred_date
    from purchase_contracts

),

-- Product variant and category information
variants as (

    select
        variants.id as variant_id,
        products.brand,
        products.category as product_category,
        spch.parent_product_category
    from {{ ref('stg_deel_it_public__variants') }} as variants
        inner join {{ ref('stg_deel_it_public__products') }} as products
            on variants.product_id = products.id
        inner join {{ ref('stg_deel_it_public__product_category_hierarchy') }} as spch
            on products.category = spch.product_category

),

-- Item procurement pricing data
item_cogs as (

    select
        rental_contract_id,
        purchase_contract_id,
        procurement_amount,
        procurement_currency
    from {{ ref('int_deel_it_item_procurement_prices') }}

),

-- NPV and expected residual values
npv_residuals as (

    select
        rental_contract_id,
        item_id,
        npv_residual_value,
        npv_residual_currency,
        expected_residual_value
    from {{ ref('int_deel_it_item_residual_values') }}

),

-- End of contract purchase costs
end_of_contract_purchase as (

    select
        rental_contract_id,
        end_of_contract_purchase_cost_usd
    from {{ ref('int_deel_it_end_of_contract_purchase_costs') }}

),

-- Clearance costs for rental returns
clearance_costs as (

    select
        rental_contract_id,
        clearance_cost_usd
    from {{ ref('int_deel_it_clearance_costs') }}

),

-- Financing costs for rental contracts
financing_costs as (

    select
        rental_contract_id,
        financing_cost_usd
    from {{ ref('int_deel_it_financing_costs') }}

),

-- Service and addon costs
servicing_costs as (

    select
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        service_cost_type,
        service_cost_usd
    from {{ ref('int_deel_it_servicing_costs') }}

),

-- Warranty costs by contract
warranty_costs as (

    select
        contract_id,
        rental_contract_id,
        purchase_contract_id,
        warranty_cost_usd
    from {{ ref('int_deel_it_warranty_costs') }}

),

-- Laptop configuration costs
laptop_config as (

    select
        contract_id,
        laptop_config_cost_usd
    from {{ ref('int_deel_it_laptop_config_costs') }}

),

-- Miscellaneous equipment costs
misc_costs as (

    select
        contract_id,
        invoice_entry_id,
        other_cost_usd,
        custom_shipping_cost_usd,
        custom_sourcing_cost_usd,
        express_shipping_cost_usd,
        redistribution_fee_cost_usd,
        repair_cost_usd,
        replacement_cost_usd
    from {{ ref('int_deel_it_misc_equipment_costs') }}

),

-- Combine all COGS components with FX conversion
cogs_components as (

    select
        contract_items.contract_id,
        npv_residuals.item_id,
        contract_items.cogs_contract_type,
        contract_items.rental_contract_id,
        contract_items.purchase_contract_id,
        servicing_costs.contract_addon_id,
        servicing_costs.service_cost_type,
        fx_rates.rate as fx_rate,
        misc_costs.invoice_entry_id,
        round(item_cogs.procurement_amount * fx_rates.rate, 2) as procurement_amount_usd,
        round(npv_residuals.expected_residual_value * fx_rates.rate, 2) as expected_residual_value_usd,
        round(coalesce(npv_residuals.npv_residual_value * fx_rates.rate, 0), 2) as npv_residual_value_usd,
        coalesce(other_costs.avg_other_cost_usd, 0) as avg_other_cost_usd,
        coalesce(end_of_contract_purchase.end_of_contract_purchase_cost_usd, 0) as end_of_contract_purchase_cost_usd,
        coalesce(clearance_costs.clearance_cost_usd, 0) as clearance_cost_usd,
        coalesce(financing_costs.financing_cost_usd, 0) as financing_cost_usd,
        coalesce(servicing_costs.service_cost_usd, 0) as service_cost_usd,
        coalesce(warranty_costs.warranty_cost_usd, 0) as warranty_cost_usd,
        coalesce(laptop_config.laptop_config_cost_usd, 0) as laptop_config_cost_usd,
        coalesce(misc_costs.other_cost_usd, 0) as other_cost_usd,
        coalesce(misc_costs.custom_shipping_cost_usd, 0) as custom_shipping_cost_usd,
        coalesce(misc_costs.custom_sourcing_cost_usd, 0) as custom_sourcing_cost_usd,
        coalesce(misc_costs.express_shipping_cost_usd, 0) as express_shipping_cost_usd,
        coalesce(misc_costs.redistribution_fee_cost_usd, 0) as redistribution_fee_cost_usd,
        coalesce(misc_costs.repair_cost_usd, 0) as repair_cost_usd,
        coalesce(misc_costs.replacement_cost_usd, 0) as replacement_cost_usd
    from contract_items
        inner join variants
            on contract_items.variant_id = variants.variant_id
        left join item_cogs
            on
                contract_items.purchase_contract_id = item_cogs.purchase_contract_id
                or contract_items.rental_contract_id = item_cogs.rental_contract_id
        left join npv_residuals
            on contract_items.rental_contract_id = npv_residuals.rental_contract_id
        left join other_costs
            on variants.product_category = other_costs.product_category
        left join end_of_contract_purchase
            on contract_items.rental_contract_id = end_of_contract_purchase.rental_contract_id
        left join clearance_costs
            on contract_items.rental_contract_id = clearance_costs.rental_contract_id
        left join financing_costs
            on contract_items.rental_contract_id = financing_costs.rental_contract_id
        left join servicing_costs
            on
                contract_items.rental_contract_id = servicing_costs.rental_contract_id
                or contract_items.purchase_contract_id = servicing_costs.purchase_contract_id
        left join warranty_costs
            on
                contract_items.rental_contract_id = warranty_costs.rental_contract_id
                or contract_items.purchase_contract_id = warranty_costs.purchase_contract_id
        left join laptop_config
            on contract_items.contract_id = laptop_config.contract_id
        left join misc_costs
            on contract_items.contract_id = misc_costs.contract_id
        left join fx_rates
            on
                fx_rates.apply_on = cast(contract_items.cogs_incurred_date as date)
                and item_cogs.procurement_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'USD'

),

-- Final COGS output with organized structure
final as (

    select
            -- Generate surrogate key for testing when contract_id is null
        {{ dbt_utils.generate_surrogate_key([
            'contract_id',
            'item_id',
            'rental_contract_id',
            'purchase_contract_id',
            'contract_addon_id',
            'invoice_entry_id'
        ]) }}
            as unique_key,
        contract_id,
        item_id,
        cogs_contract_type,
        service_cost_type,
        rental_contract_id,
        invoice_entry_id,
        fx_rate,
        purchase_contract_id,
        contract_addon_id,
        procurement_amount_usd,
        expected_residual_value_usd,
        npv_residual_value_usd,
        end_of_contract_purchase_cost_usd,
        avg_other_cost_usd,
        clearance_cost_usd,
        financing_cost_usd,
        service_cost_usd,
        warranty_cost_usd,
        laptop_config_cost_usd,
        other_cost_usd,
        custom_shipping_cost_usd,
        custom_sourcing_cost_usd,
        express_shipping_cost_usd,
        redistribution_fee_cost_usd,
        repair_cost_usd,
        replacement_cost_usd
    from cogs_components
    group by all

)

select * from final
