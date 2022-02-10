{{ config(
    schema = "psps",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["psps"]
) }}

select
    id as stripe_payment_method_id,
    customer_id as stripe_customer_id,

    billing_detail_address_city,
    billing_detail_address_country,
    billing_detail_address_line_1,
    billing_detail_address_line_2,
    billing_detail_address_postal_code,
    billing_detail_address_state,
    billing_detail_email,
    billing_detail_name,
    billing_detail_phone,
    type,
    metadata,

    livemode as is_livemode,

    created as created_at
from {{ source('stripe', 'payment_method') }}
