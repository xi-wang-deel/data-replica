-- int_deel_it_order_items

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_order_items as (

    select
        items.id,
        cast(requests.decision_at as date) as order_date,
        requests.public_id as order_id,
        requests.user_id,
        requests.status as order_status,
        items.status as order_item_status,
        items.is_approved,
        items.created_at,
        requests.decision_at,
        requests.delivery_address_id,
        items.variant_id,
        items.assignment_id,
        items.budget_amount,
        items.budget_currency,
        items.payment_schema,
        items.service_bundle_id,
        items.warranty_bundle_id,
        items.express_delivery_requested,
        requests.organization_approved_order_sequence,
        requests.user_approved_order_sequence,
        requests.organization_user_first_order_sequence,
        requests.delivery_address_country_code,
        requests.delivery_address_country_name,
        requests.delivery_address_region,
        requests.delivery_address_is_core
    from {{ ref('int_deel_it_request_items') }} as items
        inner join {{ ref('int_deel_it_requests') }} as requests
            on items.order_id = requests.id
    where
        items.is_approved
        and items.assignment_id is not null

),

variants as (

    select
        id as variant_id,
        sku,
        product_id,
        product_name,
        product_brand,
        product_category,
        parent_product_category,
        was_custom_sourced
    from {{ ref('int_deel_it_variants') }}

),

assignments as (

    select
        id as assignment_id,
        variant_id,
        item_id,
        delivery_shipment_id,
        is_store_and_reuse_delivery
    from {{ ref('stg_deel_it_public__assignments') }}
    where status != 'cancelled'

),

shipments as (

    select
        id,
        from_warehouse_id,
        warehouse_country_code,
        is_main_hofy_warehouse
    from {{ ref('int_deel_it_shipments') }}
    where shipment_type in ('delivery', 'dropshipping')

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

items as (

    select
        items.id as item_id,
        round(
            (
                items.valuation_initial_cost_amount
                * fx_rates.rate
            ),
            2
        ) as valuation_initial_cost_amount_gbp
    from {{ ref('stg_deel_it_public__items') }} as items
        left join fx_rates
            on
                fx_rates.apply_on = items.received_on
                and fx_rates.from_currency = items.valuation_initial_cost_currency
                and fx_rates.to_currency = 'GBP'

),

final as (

    select
        raw_order_items.id,
        raw_order_items.order_id,
        raw_order_items.user_id,
        raw_order_items.order_date,
        raw_order_items.order_status,
        raw_order_items.order_item_status,
        raw_order_items.is_approved,
        raw_order_items.created_at,
        raw_order_items.decision_at,
        raw_order_items.delivery_address_id,
        assignments.variant_id,
        raw_order_items.budget_amount,
        raw_order_items.budget_currency,
        raw_order_items.payment_schema,
        raw_order_items.service_bundle_id,
        raw_order_items.warranty_bundle_id,
        assignments.is_store_and_reuse_delivery as is_store_and_reuse,
        raw_order_items.assignment_id,
        shipments.from_warehouse_id,
        shipments.warehouse_country_code as from_warehouse_country_code,
        shipments.is_main_hofy_warehouse,
        raw_order_items.express_delivery_requested,
        raw_order_items.organization_approved_order_sequence,
        raw_order_items.user_approved_order_sequence,
        raw_order_items.organization_user_first_order_sequence,
        raw_order_items.delivery_address_country_code,
        raw_order_items.delivery_address_country_name,
        raw_order_items.delivery_address_region,
        raw_order_items.delivery_address_is_core,
        variants.sku,
        variants.product_id,
        variants.product_name,
        variants.product_brand,
        variants.product_category,
        variants.parent_product_category,
        variants.was_custom_sourced,
        items.valuation_initial_cost_amount_gbp as item_procurement_price_gbp
    from raw_order_items
        inner join assignments
            on raw_order_items.assignment_id = assignments.assignment_id
        left join variants
            on raw_order_items.variant_id = variants.variant_id
        left join items
            on assignments.item_id = items.item_id
        left join shipments
            on assignments.delivery_shipment_id = shipments.id

)

select *
from final
