-- fact_deel_it_inventory_daily

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with daily_events as (
    /* Import daily inventory events from the last 3 months */

    select
        date_day,
        is_last_day_of_month,
        item_id,
        variant_id,
        public_id,
        created_at,
        hofy_subsidiary_id,
        location,
        item_status,
        ownership,
        assigned_warehouse_id,
        status,
        item_event_type,
        initial_cost_currency,
        initial_cost_amount,
        current_value_currency,
        current_value_amount
    from {{ ref('int_deel_it_item_inventory_daily') }}
    where date_day > dateadd(month, -3, current_date())

),

raw_daily_inventory as (
    /* Filter for Hofy-owned items at warehouse or with courier in active statuses */

    select
        date_day,
        is_last_day_of_month,
        variant_id,
        public_id,
        item_id,
        created_at,
        hofy_subsidiary_id,
        location,
        item_status,
        ownership,
        assigned_warehouse_id,
        status,
        item_event_type,
        initial_cost_currency,
        initial_cost_amount,
        current_value_currency,
        current_value_amount
    from daily_events
    where
        ownership = 'hofy'
        and (
            location = 'at_warehouse'
            or location = 'with_courier'
        )
        and item_status in (
            'active',
            'being_repaired',
            'waiting_for_clearance',
            'damaged_by_user',
            'damaged_in_transit',
            'damaged_at_warehouse'
        )

),

items_first_shipped_date as (
    /* Get the first shipped date for each item */

    select
        item_id,
        min(with_courier_on) as first_shipped_date
    from {{ ref('int_deel_it_deliveries') }}
    group by item_id

),

items as (

    select
        id,
        product_id,
        product_brand,
        product_brand_top_20,
        parent_product_category
    from {{ ref('int_deel_it_items') }}

),

item_state_changes as (
    /* Import item grade changes with effective date ranges */

    select
        item_id,
        grade,
        apply_from,
        apply_to
    from {{ ref('int_deel_it_item_state_changes') }}

),

warehouses as (

    select
        warehouse_id,
        warehouse_name,
        hofy_warehouse_type,
        is_main_hofy_warehouse,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region
    from {{ ref('int_deel_it_warehouses') }}

),

hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name,
        located_in
    from {{ ref('stg_deel_it_public__hofy_subsidiaries') }}

),

fx_rates as (
    /* Import FX rates for currency conversion to GBP */

    select
        apply_on,
        from_currency,
        to_currency,
        rate as fx_rate
    from {{ ref('int_deel_it_fx_spine') }}

),

variants as (

    select
        id as variant_id,
        sku,
        variant_style,
        is_active,
        availability,
        product_name,
        product_brand,
        product_category,
        parent_product_category,
        manufacturer_part_code,
        recommended_retail_price_amount,
        recommended_retail_price_currency
    from {{ ref('int_deel_it_variants') }}

),


daily_inventory as (
    /* Join all dimensions and calculate derived fields */

    select
        {{ dbt_utils.generate_surrogate_key([
            'raw_daily_inventory.item_id',
            'raw_daily_inventory.date_day'
        ]) }} as unique_key,
        raw_daily_inventory.date_day,
        raw_daily_inventory.is_last_day_of_month,
        raw_daily_inventory.item_id,
        raw_daily_inventory.variant_id,
        raw_daily_inventory.public_id,
        raw_daily_inventory.created_at,
        raw_daily_inventory.hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        raw_daily_inventory.location,
        raw_daily_inventory.item_status,
        raw_daily_inventory.ownership,
        raw_daily_inventory.assigned_warehouse_id,
        raw_daily_inventory.status,
        raw_daily_inventory.item_event_type,
        raw_daily_inventory.initial_cost_currency,
        raw_daily_inventory.initial_cost_amount,
        round(
            raw_daily_inventory.initial_cost_amount * fx_rates.fx_rate,
            2
        ) as initial_cost_amount_gbp,
        raw_daily_inventory.current_value_currency,
        coalesce(
            raw_daily_inventory.current_value_amount,
            raw_daily_inventory.initial_cost_amount
        ) as current_value_amount,
        round(
            coalesce(
                raw_daily_inventory.current_value_amount,
                raw_daily_inventory.initial_cost_amount
            ) * fx_rates.fx_rate,
            2
        ) as current_value_amount_gbp,
        items_first_shipped_date.first_shipped_date,
        case
            when (
                raw_daily_inventory.current_value_amount is null
                or raw_daily_inventory.current_value_amount = raw_daily_inventory.initial_cost_amount
            )
            and (
                items_first_shipped_date.first_shipped_date is null
                or items_first_shipped_date.first_shipped_date >= raw_daily_inventory.date_day
            )
                then 'New'
            else 'Used'
        end as new_vs_used,
        items.product_id,
        items.product_brand_top_20,
        item_state_changes.grade as latest_item_grade_on_inspection,
        warehouses.warehouse_name,
        warehouses.warehouse_country_code,
        warehouses.warehouse_country_name,
        warehouses.warehouse_country_region,
        warehouses.hofy_warehouse_type,
        warehouses.is_main_hofy_warehouse,
        variants.sku,
        variants.variant_style,
        variants.is_active,
        variants.availability,
        variants.product_name,
        variants.product_brand,
        variants.product_category,
        variants.parent_product_category,
        variants.manufacturer_part_code,
        variants.recommended_retail_price_amount,
        variants.recommended_retail_price_currency
    from raw_daily_inventory
        left join items_first_shipped_date
            on raw_daily_inventory.item_id = items_first_shipped_date.item_id
        left join items
            on raw_daily_inventory.item_id = items.id
        left join item_state_changes
            on
                raw_daily_inventory.item_id = item_state_changes.item_id
                and raw_daily_inventory.date_day >= item_state_changes.apply_from
                and raw_daily_inventory.date_day < item_state_changes.apply_to
        left join warehouses
            on raw_daily_inventory.assigned_warehouse_id = warehouses.warehouse_id
        left join hofy_subsidiaries
            on raw_daily_inventory.hofy_subsidiary_id = hofy_subsidiaries.id
        left join fx_rates
            on
                raw_daily_inventory.date_day = fx_rates.apply_on
                and raw_daily_inventory.initial_cost_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'GBP'
        left join variants
            on raw_daily_inventory.variant_id = variants.variant_id

),

final as (

    select

        -- ids
        unique_key,
        assigned_warehouse_id,
        hofy_subsidiary_id,
        item_id,
        product_id,
        variant_id,

        -- strings
        current_value_currency,
        hofy_subsidiary_name,
        hofy_warehouse_type,
        initial_cost_currency,
        item_event_type,
        item_status,
        latest_item_grade_on_inspection,
        location,
        new_vs_used,
        ownership,
        parent_product_category,
        product_brand,
        product_brand_top_20,
        status,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region,
        warehouse_name,
        sku,
        variant_style,
        availability,
        product_name,
        product_category,
        manufacturer_part_code,
        recommended_retail_price_currency,

        -- numerics
        current_value_amount,
        current_value_amount_gbp,
        initial_cost_amount,
        initial_cost_amount_gbp,
        recommended_retail_price_amount,

        -- booleans
        is_last_day_of_month,
        is_main_hofy_warehouse,
        is_active,

        -- dates
        created_at,
        date_day,
        first_shipped_date

    from daily_inventory

)

select * from final
