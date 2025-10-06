-- stg_stripe_sorted__subscription_item.sql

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
        id as subscription_item_id,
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
        created as created_at,

        -- Semi-structured data
        metadata::varchar

    from {{ source('stripe_sorted', 'subscription_item') }}
)

select *
from final
