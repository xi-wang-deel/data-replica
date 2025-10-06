-- fact_deel_it_request_items.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with final as (

    select

        -- ids
        assignment_id,
        id,
        order_id,
        service_bundle_id,
        variant_id,
        warranty_bundle_id,

        -- strings
        acquisition_type,
        budget_currency,
        created_by,
        payment_schema,
        service_payment_schema,
        status,
        updated_by,
        warranty_payment_schema,

        -- numerics
        budget_amount,
        rental_term,

        -- booleans
        express_delivery_requested,
        is_approved,
        was_request_fully_approved,
        was_request_fully_disapproved,
        was_request_partially_approved,

        -- dates
        created_at,
        status_updated_at,
        updated_at

    from {{ ref('int_deel_it_request_items') }}

)

select * from final
