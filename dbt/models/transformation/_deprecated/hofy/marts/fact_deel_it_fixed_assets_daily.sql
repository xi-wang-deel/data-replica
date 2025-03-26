-- fact_deel_it_fixed_assets_daily.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
    enabled = false
) }}

with final as (

    select

        -- ids
        fixed_asset_id,
        hofy_subsidiary_id,
        id,
        item_id,

        -- strings
        fixed_asset_type,
        hofy_subsidiary_name,
        initial_cost_currency,
        item_current_location_country_code,
        item_current_location_state_name,
        net_book_value_currency,
        parent_product_category,
        product_brand_top_20,
        value_at_activation_currency,

        -- numerics
        initial_cost_amount,
        initial_cost_amount_gbp,
        net_book_value_amount,
        net_book_value_amount_gbp,
        value_at_activation_amount,
        value_at_activation_amount_gbp,

        -- booleans
        is_item_currently_with_user,
        is_last_day_of_month,

        -- dates
        calculated_at,
        created_at,
        date_day,
        disposed_at,
        last_delivered_on

    from {{ ref('stg_hofy_s3__fixed_assets_daily') }}

)

select * from final
