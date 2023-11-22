-- stripe_charges_api_data.sql

{{ config(
    materialized = 'view',
    schema = "api_stripe",
    tags = ["stripe_api"]
) }}

with charges_casted as (
    select
        *,
        parse_json(replace(outcome::variant, 'None', 'null')) as outcome_casted
    from {{ source('api','stripe_charges_api_data') }} 
)

select 
    id,
    object,
    amount,
    amount_captured,
    amount_refunded,
    application,
    application_fee,
    application_fee_amount,
    balance_transaction,
    billing_details,
    calculated_statement_descriptor,
    captured,
    created,
    currency,
    customer,
    description,
    destination,
    dispute,
    disputed,
    failure_balance_transaction,
    failure_code,
    failure_message,
    fraud_details,
    invoice,
    livemode,
    metadata,
    network_failure_code,
    on_behalf_of,
    outcome_casted['network_status'] as outcome_network_status,
    outcome_casted['reason'] as outcome_reason,
    outcome_casted['risk_level'] as outcome_risk_level,
    outcome_casted['seller_message'] as outcome_seller_message,
    outcome_casted['type'] as outcome_type,
    paid,
    payment_intent,
    payment_method,
    payment_method_details,
    receipt_email,
    receipt_number,
    receipt_url,
    refunded,
    refunds,
    review,
    shipping,
    source,
    source_transfer,
    statement_descriptor,
    statement_descriptor_suffix,
    status,
    transfer_data,
    transfer_group,
    'order' as charges_order,
    transfer
from charges_casted
