-- stg_hofy_s3__fixed_assets_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_daily_fixed_assets') }}

),

renamed as (

    select
        "calculated_at" as calculated_at,
        "created_at" as created_at,
        "date_day" as date_day,
        "disposed_at" as disposed_at,
        "fixed_asset_id" as fixed_asset_id,
        "fixed_asset_type" as fixed_asset_type,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "id" as id,
        "initial_cost_amount" as initial_cost_amount,
        "initial_cost_amount_gbp" as initial_cost_amount_gbp,
        "initial_cost_currency" as initial_cost_currency,
        "is_item_currently_with_user" as is_item_currently_with_user,
        "is_last_day_of_month" as is_last_day_of_month,
        "item_current_location_country_code" as item_current_location_country_code,
        "item_current_location_state_name" as item_current_location_state_name,
        "item_id" as item_id,
        "last_delivered_on" as last_delivered_on,
        "net_book_value_amount" as net_book_value_amount,
        "net_book_value_amount_gbp" as net_book_value_amount_gbp,
        "net_book_value_currency" as net_book_value_currency,
        "parent_product_category" as parent_product_category,
        "product_brand_top_20" as product_brand_top_20,
        "value_at_activation_amount" as value_at_activation_amount,
        "value_at_activation_amount_gbp" as value_at_activation_amount_gbp,
        "value_at_activation_currency" as value_at_activation_currency

    from source

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(
            [
                'id',
                'date_day'
            ]
        ) }} as unique_key,
        *
    from renamed

)

select * from final
