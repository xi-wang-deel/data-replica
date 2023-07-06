-- sorted_subscription_history.sql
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
    sh.subscription_id,
    sh.customer_id,
    sh.default_payment_method_id,
    sh.latest_invoice_id,

    -- Strings
    sh.billing,
    sh.collection_method,
    sh.status,

    -- Numerics
    sh.application_fee_percent,
    sh.billing_threshold_amount_gte,
    sh.days_until_due,
    sh.quantity,

    -- Booleans
    sh.is_billing_threshold_reset_billing_cycle_anchor,
    sh.is_cancel_at_period_end,
    sh.is_livemode,
    sh.is_record_active,

    -- Dates

    -- Timestamps
    sh.billing_cycle_anchor,
    sh.cancel_at,
    sh.canceled_at,
    sh.created_at,
    sh.current_period_end,
    sh.current_period_start,
    sh.ended_at

    -- Semi-structured data

from {{ ref('stg_stripe_sorted__subscription_history') }} as sh
