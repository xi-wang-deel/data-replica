-- stg_stripe_sorted__invoice.sql

{{
  config(
    materialized = 'view',
    schema = 'stripe_sorted',
    tags = ['sorted', 'hourly']
  )
}}

with final as (
    select

        -- IDs
        id as invoice_id,
        customer_id,
        payment_intent_id,
        subscription_id,

        -- Strings
        billing,
        billing_reason,
        currency,
        status,

        -- Numerics
        amount_due,
        amount_paid,
        amount_remaining,
        attempt_count,

        -- Booleans
        attempted,
        auto_advance,

        -- Dates

        -- Timestamps
        created as created_at,
        due_date,
        finalized_at

        -- Semi-structured data

    from {{ source('stripe_sorted', 'invoice') }}
)

select *
from final
