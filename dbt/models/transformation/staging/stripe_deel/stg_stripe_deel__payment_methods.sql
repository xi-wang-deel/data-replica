-- stg_stripe_deel__payment_methods.sql

{{
  config(
    materialized = 'view',
    schema = 'psps',
    tags = ['psps']
  )
}}

with final as (
    select
        -- IDs
        id as stripe_payment_method_id,
        customer_id as stripe_customer_id,

        -- Strings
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

        -- Numerics

        -- Booleans
        livemode as is_livemode,

        -- Dates

        -- Timestamps
        created as created_at

        -- Semi-structured data
    from {{ source('stripe', 'payment_method') }}
)

select *
from final
