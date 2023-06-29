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
        i.id as invoice_id,
        i.customer_id,
        i.payment_intent_id,
        i.subscription_id,

        -- Strings
        i.billing,
        i.billing_reason,
        i.currency,
        i.status,

        -- Numerics
        i.amount_due,
        i.amount_paid,
        i.amount_remaining,
        i.attempt_count,

        -- Booleans
        i.attempted,
        i.auto_advance,

        -- Dates

        -- Timestamps
        i.created as created_at,
        i.due_date,
        i.finalized_at

        -- Semi-structured data

    from {{ source('stripe_sorted', 'invoice') }} as i
)

select *
from final
