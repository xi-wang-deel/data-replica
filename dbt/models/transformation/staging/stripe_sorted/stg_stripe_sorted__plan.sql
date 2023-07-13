-- stg_stripe_sorted__plan.sql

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
        p.id as plan_id,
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
        p.created as created_at,

        -- Semi-structured data
        p.metadata

    from {{ source('stripe_sorted', 'plan') }} as p
)

select *
from final
