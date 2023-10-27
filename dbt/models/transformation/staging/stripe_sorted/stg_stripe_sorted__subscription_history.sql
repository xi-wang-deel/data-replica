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
        id as subscription_id,
        customer_id,
        default_payment_method_id,
        latest_invoice_id,

        -- Strings
        billing,
        collection_method,
        status,

        -- Numerics
        application_fee_percent,
        billing_threshold_amount_gte,
        days_until_due,
        quantity,

        -- Booleans
        billing_threshold_reset_billing_cycle_anchor as is_billing_threshold_reset_billing_cycle_anchor,
        cancel_at_period_end as is_cancel_at_period_end,
        livemode as is_livemode,
        _fivetran_active as is_record_active,

        -- Dates

        -- Timestamps
        billing_cycle_anchor,
        cancel_at,
        canceled_at,
        created as created_at,
        current_period_end,
        current_period_start,
        ended_at,
        trial_start as trial_started_at,
        trial_end as trial_ended_at,
        _fivetran_start as valid_from,
        _fivetran_end as valid_to

        -- Semi-structured data

    from {{ source('stripe_sorted', 'subscription_history') }}
)

select *
from final
