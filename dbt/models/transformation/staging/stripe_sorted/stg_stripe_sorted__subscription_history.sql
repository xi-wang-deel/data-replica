-- stg_stripe_sorted__subscription_history.sql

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
        sh.id as subscription_id,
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
        sh.billing_threshold_reset_billing_cycle_anchor as is_billing_threshold_reset_billing_cycle_anchor,
        sh.cancel_at_period_end as is_cancel_at_period_end,
        sh.livemode as is_livemode,
        sh._fivetran_active as is_record_active,

        -- Dates

        -- Timestamps
        sh.billing_cycle_anchor,
        sh.cancel_at,
        sh.canceled_at,
        sh.created as created_at,
        sh.current_period_end,
        sh.current_period_start,
        sh.ended_at,
        sh.trial_start as trial_started_at,
        sh.trial_end as trial_ended_at,
        sh._fivetran_start as valid_from,
        sh._fivetran_end as valid_to

        -- Semi-structured data

    from {{ source('stripe_sorted', 'subscription_history') }} as sh
)

select *
from final
