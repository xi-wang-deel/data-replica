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
        si.id as subscription_item_id,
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
        si.created as created_at,

        -- Semi-structured data
        si.metadata

    from {{ source('stripe_sorted', 'subscription_item') }} as si
)

select *
from final
