-- stg_hofy_s3__inventory_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_daily_inventory') }}

),

renamed as (

    select
        "assigned_warehouse_id" as assigned_warehouse_id,
        "created_at" as created_at,
        "current_value_amount" as current_value_amount,
        "current_value_amount_gbp" as current_value_amount_gbp,
        "current_value_currency" as current_value_currency,
        "date_day" as date_day,
        "first_shipped_date" as first_shipped_date,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "hofy_warehouse_type" as hofy_warehouse_type,
        "initial_cost_amount" as initial_cost_amount,
        "initial_cost_amount_gbp" as initial_cost_amount_gbp,
        "initial_cost_currency" as initial_cost_currency,
        "is_last_day_of_month" as is_last_day_of_month,
        "is_main_hofy_warehouse" as is_main_hofy_warehouse,
        "item_event_type" as item_event_type,
        "item_id" as item_id,
        "item_status" as item_status,
        "latest_item_grade_on_inspection" as latest_item_grade_on_inspection,
        "location" as location,
        "new_vs_used" as new_vs_used,
        "ownership" as ownership,
        "parent_product_category" as parent_product_category,
        "product_brand" as product_brand,
        "product_brand_top_20" as product_brand_top_20,
        "product_id" as product_id,
        "status" as status,
        "variant_id" as variant_id,
        "warehouse_country_code" as warehouse_country_code,
        "warehouse_country_name" as warehouse_country_name,
        "warehouse_country_region" as warehouse_country_region,
        "warehouse_name" as warehouse_name,
        "sku" as sku,
        "variant_style" as variant_style,
        "is_active" as is_active,
        "availability" as availability,
        "product_name" as product_name,
        "product_category" as product_category,
        "manufacturer_part_code" as manufacturer_part_code,
        "recommended_retail_price_amount" as recommended_retail_price_amount,
        "recommended_retail_price_currency" as recommended_retail_price_currency

    from source

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(
            [
                'item_id',
                'date_day'
            ]
        ) }} as unique_key,
        *
    from renamed

)

select * from final
