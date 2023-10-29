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
        id as plan_id,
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
        created as created_at,

        -- Semi-structured data
        metadata::text

    from {{ source('stripe_sorted', 'plan') }}
)

select *
from final
