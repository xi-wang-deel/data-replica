{{ config(
    materialized = 'view',
    schema = "api_stripe",
    tags = ["api_stripe"]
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