-- fact_stripe_charges.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['bi_daily']
) }}

select
    -- IDs
    stripe_charge_id,
    stripe_balance_transaction_id,
    stripe_bank_account_id,
    stripe_card_id,
    stripe_customer_id,
    stripe_invoice_id,
    stripe_payment_intent_id,
    stripe_payment_method_id,
    stripe_source_id,
    stripe_transfer_id,
    connected_account_id,
    invoice_id,

    -- Strings
    application,
    billing_detail_address_city,
    billing_detail_address_country,
    billing_detail_address_line_1,
    billing_detail_address_line_2,
    billing_detail_address_postal_code,
    billing_detail_address_state,
    billing_detail_email,
    billing_detail_name,
    billing_detail_phone,
    calculated_statement_descriptor,
    currency,
    description,
    destination,
    failure_code,
    failure_message,
    fraud_details_user_report,
    fraud_details_stripe_report,
    on_behalf_of,
    outcome_network_status,
    outcome_reason,
    outcome_risk_level,
    outcome_seller_message,
    outcome_type,
    receipt_email,
    receipt_number,
    receipt_url,
    shipping_address_city,
    shipping_address_country,
    shipping_address_line_1,
    shipping_address_line_2,
    shipping_address_postal_code,
    shipping_address_state,
    shipping_carrier,
    shipping_name,
    shipping_phone,
    shipping_tracking_number,
    source_transfer,
    statement_descriptor,
    status,
    transfer_data_destination,
    transfer_group,

    -- Numerics
    amount,
    amount_refunded,
    application_fee_amount,
    outcome_risk_score,

    -- Booleans
    is_captured,
    is_livemode,
    is_paid,
    is_refunded,

    -- Dates

    -- Timestamps
    created_at

    -- Semi-structured data
from {{ ref('stg_stripe_deel__charges') }}
