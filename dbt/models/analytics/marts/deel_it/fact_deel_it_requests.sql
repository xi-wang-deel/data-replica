-- fact_deel_it_requests.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with final as (

    select

        -- ids
        delivery_address_id,
        id,
        organization_id,
        public_id,
        residence_address_id,
        user_id,

        -- strings
        created_by,
        decision_by,
        delivery_address_country_code,
        delivery_address_country_name,
        delivery_address_region,
        delivery_fee_currency,
        express_delivery_fee_currency,
        note,
        status,
        updated_by,

        -- numerics
        delivery_fee_amount,
        express_delivery_fee_amount,
        organization_approved_order_sequence,
        organization_user_first_order_sequence,
        user_approved_order_sequence,

        -- booleans
        auto_approved,
        delivery_address_is_core,
        is_manager_order,
        was_request_fully_approved,
        was_request_fully_disapproved,
        was_request_partially_approved,

        -- dates
        created_at,
        decision_at,
        updated_at

    from {{ ref('int_deel_it_requests') }}

)

select * from final
