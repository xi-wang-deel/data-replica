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
    p.plan_id,
    p.product_id,

    -- Strings
    p.aggregate_usage,
    p.billing_scheme,
    p.currency,
    p.interval,
    p.nickname,
    p.tiers_mode,
    p.transform_usage_round,
    p.usage_type,

    -- Numerics
    p.amount,
    p.interval_count,
    p.transform_usage_divide_by,
    p.trial_period_days,

    -- Booleans
    p.active,
    p.livemode,
    p.is_deleted,

    -- Dates

    -- Timestamps
    p.created_at,

    -- Semi-structured data
    p.metadata

from {{ ref('stg_stripe_sorted__plan') }} as p
