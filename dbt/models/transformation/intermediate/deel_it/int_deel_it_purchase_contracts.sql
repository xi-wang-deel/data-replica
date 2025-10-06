-- int_deel_it_purchase_contracts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_purchase_contracts as (

    select
        purchase_contracts.id,
        purchase_contracts.contract_id,
        purchase_contracts.organization_id,
        purchase_contracts.billing_entity_id,
        purchase_contracts.billing_to_address_id,
        purchase_contracts.hofy_subsidiary_id,
        purchase_contracts.created_at,
        purchase_contracts.status,
        purchase_contracts.variant_id,
        purchase_contracts.payment_schema,
        purchase_contracts.base_price_amount,
        purchase_contracts.unit_price_amount,
        purchase_contracts.unit_price_currency,
        purchase_contracts.price_amount,
        purchase_contracts.price_currency,
        purchase_contracts.storefront_fee,
        purchase_contracts.pending_on,
        purchase_contracts.purchased_on,
        purchase_contracts.cancelled_on,
        purchase_contracts.country_multiplier
    from {{ ref('stg_deel_it_public__purchase_contracts') }} as purchase_contracts
    where
        purchase_contracts.organization_id not in (
            select exc_organizations.organization_id from {{ ref('stg_seeds__deel_it_excluded_organizations') }} as exc_organizations
        )
        and purchase_contracts.id is not null
        and purchase_contracts.status != 'cancelled'

),

service_addons as (

    select
        purchase_contract_id,
        duration as latest_service_addon_duration,
        initial_duration as initial_service_addon_duration
    from {{ ref('int_deel_it_contract_addons') }}
    where
        purchase_contract_id is not null
        and addon_type = 'service'
        and is_latest_addon_type_entry

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

procurement_prices as (

    select
        purchase_contract_id,
        procurement_amount,
        procurement_currency
    from {{ ref('int_deel_it_item_procurement_prices') }}
    where purchase_contract_id is not null

),

variant_to_product_category as (

    select
        variants.id as variant_id,
        products.category as product_category
    from {{ ref('stg_deel_it_public__variants') }} as variants
        inner join {{ ref('stg_deel_it_public__products') }} as products
            on variants.product_id = products.id

),

purchase_assignments as (

    select distinct
        purchase_contract_id,
        was_ever_delivered
    from {{ ref('int_deel_it_assignments') }}
    where
        contract_type = 'purchase'
        and purchase_contract_id is not null
        and item_id is not null

),

purchase_shipments_map as (

    select
        purchase_contracts.id as purchase_contract_id,
        assignments.delivery_shipment_id as first_shipment_id
    from {{ ref('int_deel_it_assignments') }} as assignments
        left join {{ ref('stg_deel_it_public__purchase_contracts') }} as purchase_contracts
            on assignments.contract_id = purchase_contracts.contract_id
    where assignments.item_assignment_sequence = 1

),

assigned_purchase_contract_ids as (

    select purchase_contract_id
    from purchase_assignments

),

delivered_purchase_contract_ids as (

    select purchase_contract_id
    from purchase_assignments
    where was_ever_delivered

),

discounts as (

    select
        id as purchase_contract_id,
        discount_amount,
        discount_currency,
        list_price_amount,
        list_price_currency
    from {{ ref('int_deel_it_list_pricing_purchase_contracts') }}

),

final as (

    select
        raw_purchase_contracts.id,
        raw_purchase_contracts.contract_id,
        coalesce(
            raw_purchase_contracts.organization_id,
            null
        ) as organization_id,
        raw_purchase_contracts.billing_entity_id,
        raw_purchase_contracts.billing_to_address_id,
        raw_purchase_contracts.hofy_subsidiary_id,
        raw_purchase_contracts.created_at,
        raw_purchase_contracts.status,
        raw_purchase_contracts.variant_id,
        variant_to_product_category.product_category,
        raw_purchase_contracts.payment_schema,
        service_addons.latest_service_addon_duration,
        service_addons.initial_service_addon_duration,
        raw_purchase_contracts.base_price_amount,
        raw_purchase_contracts.unit_price_amount,
        raw_purchase_contracts.unit_price_currency,
        raw_purchase_contracts.price_amount,
        raw_purchase_contracts.price_currency,
        raw_purchase_contracts.storefront_fee,
        fx_rates_to_gbp.rate as exchange_rate_from_local_currency_to_gbp,
        raw_purchase_contracts.price_amount * fx_rates_to_gbp.rate as purchase_price_gbp,
        raw_purchase_contracts.price_amount * fx_rates_to_usd.rate as purchase_price_usd,
        discounts.discount_amount,
        discounts.discount_currency,
        discounts.list_price_amount,
        discounts.list_price_currency,
        raw_purchase_contracts.pending_on,
        raw_purchase_contracts.purchased_on,
        raw_purchase_contracts.cancelled_on,
        raw_purchase_contracts.country_multiplier,
        procurement_prices.procurement_amount,
        procurement_prices.procurement_currency,
        purchase_shipments_map.first_shipment_id as delivery_shipment_id,
        coalesce(
            raw_purchase_contracts.id in (select assigned_purchase_contract_ids.purchase_contract_id from assigned_purchase_contract_ids),
            false
        ) as was_ever_assigned,
        coalesce(
            raw_purchase_contracts.id in (select delivered_purchase_contract_ids.purchase_contract_id from delivered_purchase_contract_ids),
            false
        ) as was_ever_delivered
    from raw_purchase_contracts
        left join service_addons
            on raw_purchase_contracts.id = service_addons.purchase_contract_id
        inner join variant_to_product_category
            on raw_purchase_contracts.variant_id = variant_to_product_category.variant_id
        left join procurement_prices
            on raw_purchase_contracts.id = procurement_prices.purchase_contract_id
        left join purchase_shipments_map
            on raw_purchase_contracts.id = purchase_shipments_map.purchase_contract_id
        left join discounts
            on raw_purchase_contracts.id = discounts.purchase_contract_id
        left join fx_rates as fx_rates_to_gbp
            on
                raw_purchase_contracts.pending_on = fx_rates_to_gbp.apply_on
                and raw_purchase_contracts.price_currency = fx_rates_to_gbp.from_currency
                and fx_rates_to_gbp.to_currency = 'GBP'
        left join fx_rates as fx_rates_to_usd
            on
                raw_purchase_contracts.pending_on = fx_rates_to_usd.apply_on
                and raw_purchase_contracts.price_currency = fx_rates_to_usd.from_currency
                and fx_rates_to_usd.to_currency = 'USD'

)

select *
from final
