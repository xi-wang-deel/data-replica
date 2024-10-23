-- fact_deel_it_deliveries.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        assignment_id,
        assignment_public_id,
        contract_id,
        item_id,
        order_id,
        organization_id,
        partner_organization_id,
        product_id,
        rental_contract_id,
        shipment_id,
        shipment_public_id,
        user_id,
        variant_id,
        warehouse_id,

        -- strings
        assignment_exception,
        assignment_notes,
        assignment_status,
        configuration_status,
        item_ownership,
        manufacturer_part_code,
        organization_name,
        product_category,
        product_name,
        shipment_status,
        shipment_type,
        sku,
        supplier_name,
        to_country,
        to_country_name,
        tracking_link,
        update_otd_reason,
        warehouse_country_code,

        -- numerics
        calendar_days_since_order,
        days_from_order_date_to_with_courier_on,
        delivery_elapsed_working_days,
        organization_approved_order_sequence,
        organization_user_first_order_sequence,
        user_approved_order_sequence,
        valuation_initial_cost_amount_gbp,

        -- booleans
        express_delivery_requested,
        is_backorder,
        is_fully_stocked_line,
        is_loaner,
        is_main_hofy_warehouse,
        is_redistribution,
        is_replacement,
        to_country_is_core,
        was_advance_notice,
        was_customer_promise,
        was_delivered_before_start,
        was_new_starter_delivery,
        was_not_in_stock,
        was_on_time_delivery,
        was_valid_otd_assignment,

        -- dates
        configured_at,
        delivered_on,
        delivery_pending_at,
        employee_start_date,
        latest_delivery_on,
        order_date,
        sla_target_date,
        with_courier_on

    from {{ ref('stg_hofy_s3__deliveries') }}

)

select * from final
