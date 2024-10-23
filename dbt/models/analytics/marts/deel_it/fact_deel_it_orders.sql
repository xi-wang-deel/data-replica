-- fact_deel_it_orders.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        delivery_address_id,
        order_id,
        residence_address_id,
        user_id,

        -- strings
        delivery_fee_currency,
        express_delivery_fee_currency,
        to_country_region,

        -- numerics
        delivery_fee_amount,
        express_delivery_fee_amount,
        issue_count,

        -- booleans
        is_manager_order,
        to_country_is_core,
        was_happy_order,
        was_nenc,
        was_otif,
        was_request_fully_approved,
        was_request_partially_approved,

        -- dates
        ordered_at

    from {{ ref('stg_hofy_s3__orders') }}

)

select * from final
