-- sorted_invoice.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'stripe_sorted',
    tags = ['sorted','hourly']
  )
}}

select

    -- IDs
    i.invoice_id,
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
    i.created_at,
    i.due_date,
    i.finalized_at

    -- Semi-structured data

from {{ ref('stg_stripe_sorted__invoice') }} as i
