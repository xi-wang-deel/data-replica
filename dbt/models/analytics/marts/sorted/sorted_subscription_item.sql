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
    subscription_item_id,
    subscription_id,
    plan_id,

    -- Strings

    -- Numerics
    billing_thresholds_amount_gte,
    quantity,

    -- Booleans
    billing_thresholds_reset_billing_cycle_anchor,

    -- Dates

    -- Timestamps
    created_at

    -- Semi-structured data

from {{ ref('stg_stripe_sorted__subscription_item') }}
