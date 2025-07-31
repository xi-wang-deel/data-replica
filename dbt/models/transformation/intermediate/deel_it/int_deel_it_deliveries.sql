-- int_deel_it_deliveries

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with assignments as (

    select
        id as assignment_id,
        public_id as assignment_public_id,
        order_id,
        user_id,
        item_id,
        item_ownership,
        contract_id,
        rental_contract_id,
        delivery_pending_at,
        cast(delivery_pending_at as date) as order_date,
        delivered_on,
        datediff('day', delivery_pending_at, current_date()) as calendar_days_since_order,
        latest_delivery_on,
        update_otd_reason,
        delivery_shipment_id,
        express_delivery_requested,
        status as assignment_status,
        is_loaner,
        is_replacement,
        is_redistribution,
        assignment_exception,
        was_new_starter_delivery,
        organization_approved_order_sequence,
        user_approved_order_sequence,
        organization_user_first_order_sequence,
        configuration_status,
        configured_at,
        assignment_notes,
        supplier_name
    from {{ ref('int_deel_it_assignments') }}

),

users as (

    select
        id as user_id,
        organization_id,
        employee_start_date
    from {{ ref('stg_deel_it_public__users') }}

),

organizations as (

    select
        id as organization_id,
        name as organization_name,
        partner_organization_id
    from {{ ref('stg_deel_it_public__organizations') }}

),

shipments as (

    select
        id as shipment_id,
        public_id,
        status as shipment_status,
        shipment_type,
        warehouse_id,
        is_main_hofy_warehouse,
        from_country as warehouse_country_code,
        tracking_link,
        with_courier_on,
        completed_on,
        to_country,
        to_country_state,
        to_country_name,
        to_country_region,
        to_country_is_core,
        is_backorder
    from {{ ref('int_deel_it_shipments') }}
    where
        shipment_type in (
            'dropshipping',
            'delivery'
        )

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate as fx_rate
    from {{ ref('int_deel_it_fx_spine') }}

),

items as (

    select
        items.id as item_id,
        items.variant_id,
        round(
            (
                items.valuation_initial_cost_amount
                * fx_rates.fx_rate
            ),
            2
        ) as valuation_initial_cost_amount_gbp
    from {{ ref('stg_deel_it_public__items') }} as items
        left join fx_rates
            on
                items.received_on = fx_rates.apply_on
                and items.valuation_initial_cost_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'GBP'

),

variants as (

    select
        id as variant_id,
        sku,
        manufacturer_part_code,
        product_id,
        product_name,
        product_category
    from {{ ref('int_deel_it_variants') }}

),

delivery_outcomes as (

    select
        assignment_id,
        sla_target_date_v1,
        sla_target_date_v2,
        sla_target_date_v3,
        sla_target_date_v3 as sla_target_date,
        was_advance_notice_v1,
        was_advance_notice_v2,
        was_advance_notice_v3,
        was_advance_notice_v3 as was_advance_notice,
        was_delivered_before_start,
        delivery_elapsed_working_days,
        was_on_time_delivery_v1,
        was_on_time_delivery_v2,
        was_on_time_delivery_v3,
        was_on_time_delivery_v3 as was_on_time_delivery,
        was_customer_promise,
        was_valid_otd_assignment
    from {{ ref('int_deel_it_delivery_outcomes') }}

),

final as (

    select
        assignments.assignment_id,
        assignments.assignment_public_id,
        assignments.order_id,
        shipments.shipment_id,
        shipments.public_id as shipment_public_id,
        assignments.contract_id,
        assignments.rental_contract_id,
        users.user_id,
        users.organization_id,
        assignments.item_id,
        assignments.item_ownership,
        items.valuation_initial_cost_amount_gbp,
        users.employee_start_date,
        organizations.organization_name,
        organizations.partner_organization_id,
        shipments.warehouse_id,
        shipments.is_main_hofy_warehouse,
        shipments.warehouse_country_code,
        shipments.to_country,
        shipments.to_country_name,
        shipments.to_country_state,
        shipments.to_country_region,
        shipments.to_country_is_core,
        assignments.delivery_pending_at,
        assignments.order_date,
        assignments.calendar_days_since_order,
        assignments.express_delivery_requested,
        shipments.with_courier_on,
        assignments.delivered_on,
        datediff('day', assignments.order_date, shipments.with_courier_on) as days_from_order_date_to_with_courier_on,
        variants.variant_id,
        variants.sku,
        variants.manufacturer_part_code,
        variants.product_id,
        variants.product_name,
        variants.product_category,
        shipments.shipment_status,
        shipments.shipment_type,
        shipments.tracking_link,
        assignments.assignment_status,
        assignments.is_loaner,
        assignments.is_replacement,
        assignments.is_redistribution,
        assignments.assignment_exception,
        assignments.was_new_starter_delivery,
        assignments.latest_delivery_on,
        assignments.update_otd_reason,
        row_number() over (
            partition by assignments.item_id
            order by shipments.completed_on asc
        ) as item_delivery_sequence,
        row_number() over (
            partition by assignments.item_id
            order by shipments.completed_on desc
        ) as item_delivery_reverse_sequence,
        row_number() over (
            partition by assignments.contract_id
            order by shipments.completed_on desc
        ) as contract_delivery_reverse_sequence,
        assignments.organization_approved_order_sequence,
        assignments.user_approved_order_sequence,
        assignments.organization_user_first_order_sequence,
        delivery_outcomes.sla_target_date_v1,
        delivery_outcomes.sla_target_date_v2,
        delivery_outcomes.sla_target_date_v3,
        delivery_outcomes.sla_target_date,
        delivery_outcomes.was_advance_notice_v1,
        delivery_outcomes.was_advance_notice_v2,
        delivery_outcomes.was_advance_notice_v3,
        delivery_outcomes.was_advance_notice,
        delivery_outcomes.was_delivered_before_start,
        delivery_outcomes.delivery_elapsed_working_days,
        delivery_outcomes.was_on_time_delivery_v1,
        delivery_outcomes.was_on_time_delivery_v2,
        delivery_outcomes.was_on_time_delivery_v3,
        delivery_outcomes.was_on_time_delivery,
        delivery_outcomes.was_customer_promise,
        delivery_outcomes.was_valid_otd_assignment,
        shipments.is_backorder,
        assignments.configuration_status,
        assignments.configured_at,
        assignments.assignment_notes,
        assignments.supplier_name
    from assignments
        inner join shipments
            on assignments.delivery_shipment_id = shipments.shipment_id
        left join users
            on assignments.user_id = users.user_id
        left join organizations
            on users.organization_id = organizations.organization_id
        left join items
            on assignments.item_id = items.item_id
        left join variants
            on items.variant_id = variants.variant_id
        left join delivery_outcomes
            on assignments.assignment_id = delivery_outcomes.assignment_id
    order by shipments.completed_on desc

)

select * from final
