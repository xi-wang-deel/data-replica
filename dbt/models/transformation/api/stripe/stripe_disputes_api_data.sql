-- stripe_disputes_api_data.sql

{{ config(
    materialized = 'view',
    schema = "api_stripe",
    tags = ["stripe_api"]
) }}

select 
    created,
    balance_transaction,
    status,
    reason,
    balance_transactions,
    charge,
    object,
    livemode,
    metadata,
    currency,
    evidence_details,
    evidence,
    payment_intent,
    is_charge_refundable,
    id,
    amount
from {{ source('api','stripe_disputes_api_data') }} 
