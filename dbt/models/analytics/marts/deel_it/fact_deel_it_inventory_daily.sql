-- fact_deel_it_inventory_daily.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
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

    from {{ ref('stg_hofy_s3__inventory_daily') }}

)

select * from final
