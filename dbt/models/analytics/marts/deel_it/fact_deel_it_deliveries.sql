-- fact_deel_it_deliveries.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with raw_deliveries as (

    select
        assignment_id,
        assignment_public_id,
        order_id,
        shipment_id,
        shipment_public_id,
        contract_id,
        rental_contract_id,
        user_id,
        organization_id,
        item_id,
        item_ownership,
        valuation_initial_cost_amount_gbp,
        employee_start_date,
        organization_name,
        partner_organization_id,
        warehouse_id,
        is_main_hofy_warehouse,
        warehouse_country_code,
        to_country,
        to_country_name,
        to_country_is_core,
        delivery_pending_at,
        order_date,
        calendar_days_since_order,
        express_delivery_requested,
        tracking_link,
        with_courier_on,
        delivered_on,
        days_from_order_date_to_with_courier_on,
        variant_id,
        sku,
        manufacturer_part_code,
        product_id,
        product_name,
        product_category,
        shipment_status,
        shipment_type,
        assignment_status,
        is_loaner,
        is_replacement,
        is_redistribution,
        is_backorder,
        configuration_status,
        configured_at,
        assignment_exception,
        was_new_starter_delivery,
        latest_delivery_on,
        update_otd_reason,
        organization_approved_order_sequence,
        user_approved_order_sequence,
        organization_user_first_order_sequence,
        sla_target_date,
        was_advance_notice,
        was_delivered_before_start,
        delivery_elapsed_working_days,
        was_on_time_delivery,
        was_customer_promise,
        was_valid_otd_assignment,
        assignment_notes,
        supplier_name
    from {{ ref('int_deel_it_deliveries') }}

),

shipping_elapsed_working_days as (

    select
        assignment_id,
        working_days_from_order_date_to_with_courier_on
    from {{ ref('int_deel_it_deliveries_shipping_working_days') }}

),

stock_levels as (

    select
        raw_deliveries.assignment_id,
        (
            raw_deliveries.shipment_type = 'dropshipping'
            or shipping_elapsed_working_days.working_days_from_order_date_to_with_courier_on > 1
        ) as was_not_in_stock,
        (
            (
                raw_deliveries.is_main_hofy_warehouse
                or raw_deliveries.warehouse_country_code in (
                    'BR', 'IN', 'PH'
                )
            )
            and raw_deliveries.was_valid_otd_assignment
            and not raw_deliveries.is_redistribution
            and raw_deliveries.product_category = 'laptop'
        ) as is_fully_stocked_line
    from raw_deliveries
        left join shipping_elapsed_working_days
            on
                raw_deliveries.assignment_id
                = shipping_elapsed_working_days.assignment_id

),

final as (

    select
        -- ids
        raw_deliveries.assignment_id,
        raw_deliveries.assignment_public_id,
        raw_deliveries.contract_id,
        raw_deliveries.item_id,
        raw_deliveries.order_id,
        raw_deliveries.organization_id,
        raw_deliveries.partner_organization_id,
        raw_deliveries.product_id,
        raw_deliveries.rental_contract_id,
        raw_deliveries.shipment_id,
        raw_deliveries.shipment_public_id,
        raw_deliveries.user_id,
        raw_deliveries.variant_id,
        raw_deliveries.warehouse_id,

        -- strings
        raw_deliveries.assignment_exception,
        raw_deliveries.assignment_notes,
        raw_deliveries.assignment_status,
        raw_deliveries.configuration_status,
        raw_deliveries.item_ownership,
        raw_deliveries.manufacturer_part_code,
        raw_deliveries.organization_name,
        raw_deliveries.product_category,
        raw_deliveries.product_name,
        raw_deliveries.shipment_status,
        raw_deliveries.shipment_type,
        raw_deliveries.sku,
        raw_deliveries.supplier_name,
        raw_deliveries.to_country,
        raw_deliveries.to_country_name,
        raw_deliveries.tracking_link,
        raw_deliveries.update_otd_reason,
        raw_deliveries.warehouse_country_code,

        -- numerics
        raw_deliveries.calendar_days_since_order,
        raw_deliveries.days_from_order_date_to_with_courier_on,
        raw_deliveries.delivery_elapsed_working_days,
        raw_deliveries.organization_approved_order_sequence,
        raw_deliveries.organization_user_first_order_sequence,
        raw_deliveries.user_approved_order_sequence,
        raw_deliveries.valuation_initial_cost_amount_gbp,

        -- booleans
        raw_deliveries.express_delivery_requested,
        raw_deliveries.is_backorder,
        stock_levels.is_fully_stocked_line,
        raw_deliveries.is_loaner,
        raw_deliveries.is_main_hofy_warehouse,
        raw_deliveries.is_redistribution,
        raw_deliveries.is_replacement,
        raw_deliveries.to_country_is_core,
        raw_deliveries.was_advance_notice,
        raw_deliveries.was_customer_promise,
        raw_deliveries.was_delivered_before_start,
        raw_deliveries.was_new_starter_delivery,
        stock_levels.was_not_in_stock,
        raw_deliveries.was_on_time_delivery,
        raw_deliveries.was_valid_otd_assignment,

        -- dates
        raw_deliveries.configured_at,
        raw_deliveries.delivered_on,
        raw_deliveries.delivery_pending_at,
        raw_deliveries.employee_start_date,
        raw_deliveries.latest_delivery_on,
        raw_deliveries.order_date,
        raw_deliveries.sla_target_date,
        raw_deliveries.with_courier_on

    from raw_deliveries
        left join stock_levels
            on raw_deliveries.assignment_id = stock_levels.assignment_id

)

select * from final
