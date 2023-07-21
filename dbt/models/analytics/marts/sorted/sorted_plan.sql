-- sorted_plan.sql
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
    plan_id,
    product_id,

    -- Strings
    aggregate_usage,
    billing_scheme,
    currency,
    interval,
    nickname,
    tiers_mode,
    transform_usage_round,
    usage_type,

    -- Numerics
    amount,
    interval_count,
    transform_usage_divide_by,
    trial_period_days,

    -- Booleans
    active,
    livemode,
    is_deleted,

    -- Dates

    -- Timestamps
    created_at

from {{ ref('stg_stripe_sorted__plan') }}
