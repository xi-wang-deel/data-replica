-- fact_deel_it_order_items.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with raw_order_items as (

    select
        -- ids
        id,
        order_id,
        user_id,
        assignment_id,
        delivery_address_id,
        variant_id,
        product_id,
        service_bundle_id,
        warranty_bundle_id,

        -- strings
        order_status,
        order_item_status,
        sku,
        product_name,
        product_brand,
        product_category,
        parent_product_category,
        budget_currency,
        payment_schema,

        -- numerics
        budget_amount,
        organization_approved_order_sequence,
        user_approved_order_sequence,
        organization_user_first_order_sequence,

        -- booleans
        is_approved,
        was_custom_sourced,
        express_delivery_requested,

        -- dates
        created_at,
        decision_at

    from {{ ref('int_deel_it_order_items') }}

),

assignment_to_contract as (

    select
        id as assignment_id,
        item_id,
        delivery_shipment_id,
        contract_id
    from {{ ref('int_deel_it_assignments') }}

),

shipments as (

    select
        id,
        warehouse_id,
        warehouse_name,
        warehouse_country_name,
        warehouse_country_region,
        is_warehouse_in_core_country,
        is_main_hofy_warehouse
    from {{ ref('int_deel_it_shipments') }}

),

tcv as (

    select
        contract_id,
        sum(tcv_gbp) as tcv_gbp
    from {{ ref('int_deel_it_equipment_tcv') }}
    group by contract_id

),

custom_sourcing_fee as (

    select
        contract_id,
        sum(revenue_gbp) as custom_sourcing_fee_gbp
    from {{ ref('int_deel_it_invoice_entries') }}
    where invoice_entry_type = 'custom_sourcing' -- no deferral so not a problem
    group by contract_id

),

assignments as (

    select
        assignment_to_contract.assignment_id,
        assignment_to_contract.item_id,
        assignment_to_contract.contract_id,
        assignment_to_contract.delivery_shipment_id,
        tcv.tcv_gbp,
        custom_sourcing_fee.custom_sourcing_fee_gbp
    from assignment_to_contract
        left join tcv
            on assignment_to_contract.contract_id = tcv.contract_id
        left join custom_sourcing_fee
            on assignment_to_contract.contract_id = custom_sourcing_fee.contract_id

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

first_deliveries as (

    select
        item_id,
        to_country as to_country_code,
        to_country_name,
        to_country_state,
        to_country_region,
        to_country_is_core,
        with_courier_on,
        delivered_on
    from {{ ref('int_deel_it_deliveries') }}
    where item_delivery_sequence = 1

),

users as (

    select
        user_id,
        organization_id,
        organization_name
    from {{ ref('int_deel_it_users') }}

),

final as (

    select
        -- ids
        raw_order_items.id,
        raw_order_items.order_id,
        raw_order_items.assignment_id,
        assignments.contract_id,
        assignments.item_id,
        raw_order_items.user_id,
        users.organization_id,
        raw_order_items.delivery_address_id,
        raw_order_items.variant_id,
        raw_order_items.service_bundle_id,
        raw_order_items.warranty_bundle_id,
        shipments.warehouse_id,

        -- strings
        raw_order_items.order_status,
        raw_order_items.order_item_status,
        users.organization_name,
        raw_order_items.sku,
        raw_order_items.product_name,
        raw_order_items.product_brand,
        raw_order_items.product_category,
        raw_order_items.parent_product_category,
        raw_order_items.budget_currency,
        raw_order_items.payment_schema,
        first_deliveries.to_country_code,
        first_deliveries.to_country_name,
        first_deliveries.to_country_region,
        shipments.warehouse_name,
        shipments.warehouse_country_name,
        shipments.warehouse_country_region,

        -- numerics
        raw_order_items.budget_amount,
        (
            raw_order_items.budget_amount
            * fx_rates_to_gbp.rate
        ) as budget_amount_gbp,
        assignments.custom_sourcing_fee_gbp,
        assignments.tcv_gbp,
        raw_order_items.organization_approved_order_sequence,
        raw_order_items.user_approved_order_sequence,
        raw_order_items.organization_user_first_order_sequence,

        -- booleans
        raw_order_items.is_approved,
        raw_order_items.was_custom_sourced,
        raw_order_items.express_delivery_requested,
        first_deliveries.to_country_is_core,
        shipments.is_warehouse_in_core_country,
        shipments.is_main_hofy_warehouse,

        -- dates
        raw_order_items.created_at,
        raw_order_items.decision_at,
        first_deliveries.with_courier_on,
        first_deliveries.delivered_on

    from raw_order_items
        left join assignments
            on raw_order_items.assignment_id = assignments.assignment_id
        left join first_deliveries
            on assignments.item_id = first_deliveries.item_id
        left join fx_rates as fx_rates_to_gbp
            on
                cast(raw_order_items.created_at as date) = fx_rates_to_gbp.apply_on
                and raw_order_items.budget_currency = fx_rates_to_gbp.from_currency
                and fx_rates_to_gbp.to_currency = 'GBP'
        left join shipments
            on assignments.delivery_shipment_id = shipments.id
        left join users
            on raw_order_items.user_id = users.user_id

)

select * from final
