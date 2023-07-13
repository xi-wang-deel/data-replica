-- sorted_subscription_item.sql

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
    si.subscription_item_id,
    si.subscription_id,
    si.plan_id,

    -- Strings

    -- Numerics
    si.billing_thresholds_amount_gte,
    si.quantity,

    -- Booleans
    si.billing_thresholds_reset_billing_cycle_anchor,

    -- Dates

    -- Timestamps
    si.created_at,

    -- Semi-structured data
    si.metadata

from {{ ref('stg_stripe_sorted__subscription_item') }} as si
