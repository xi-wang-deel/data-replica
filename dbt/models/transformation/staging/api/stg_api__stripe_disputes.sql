-- stg_api__stripe_disputes.sql

{{ config(
    materialized = 'view',
    schema = "api_stripe",
    tags = ["stripe_api"]
) }}

select
    -- IDs
    id as stripe_dispute_id,
    balance_transaction as balance_transaction_id,
    charge as stripe_charge_id,
    payment_intent as payment_intent_id,

    -- Strings
    status,
    reason,
    object,
    currency,


    -- Numerics
    amount::number as amount,

    -- Booleans
    livemode::boolean as livemode,
    is_charge_refundable::boolean as is_charge_refundable,

    -- Dates

    -- Timestamps
    to_timestamp(created::int) as created,

    -- Semi-structured data
    balance_transactions,
    metadata,
    evidence_details,
    evidence
from {{ source('api','stripe_disputes_api_data') }}
