-- stg_api__stripe_charges.sql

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
    -- IDs
    id as stripe_charge_id,
    balance_transaction as stripe_balance_transaction_id,
    customer as stripe_customer_id,
    dispute as stripe_dispute_id,
    failure_balance_transaction as stripe_failure_balance_transaction_id,
    invoice as stripe_invoice_id,
    payment_intent as stripe_payment_intent_id,
    payment_method as stripe_payment_method_id,
    review as stripe_review_id,
    source_transfer as stripe_source_transfer_id,
    transfer as stripe_transfer_id,

    -- Strings
    object,
    application,
    application_fee,
    calculated_statement_descriptor,
    currency,
    description,
    destination,
    failure_code,
    failure_message,
    network_failure_code,
    outcome_casted['network_status'] as outcome_network_status,
    outcome_casted['reason'] as outcome_reason,
    outcome_casted['risk_level'] as outcome_risk_level,
    outcome_casted['seller_message'] as outcome_seller_message,
    outcome_casted['type'] as outcome_type,
    receipt_email,
    receipt_number,
    receipt_url,
    statement_descriptor,
    statement_descriptor_suffix,
    status,
    transfer_group,
    'order' as charges_order,

    -- Numerics
    amount::number as amount,
    amount_captured::number as amount_captured,
    amount_refunded::number as amount_refunded,
    application_fee_amount::number as application_fee_amount,

    -- Booleans
    captured::boolean as captured,
    disputed::boolean as disputed,
    livemode::boolean as livemode,
    on_behalf_of::boolean as on_behalf_of,
    paid::boolean as paid,
    refunded::boolean as refunded,

    -- Dates

    -- Timestamps
    to_timestamp(created::int) as created,

    -- Semi-structured data
    billing_details,
    fraud_details,
    metadata,
    payment_method_details,
    refunds,
    shipping,
    source,
    transfer_data
from charges_casted
