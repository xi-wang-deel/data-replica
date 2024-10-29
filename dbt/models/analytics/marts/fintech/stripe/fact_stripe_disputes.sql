-- fact_stripe_disputes.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['bi_daily']
) }}

select
    -- IDs
    stripe_dispute_id,
    stripe_charge_id,
    connected_account_id,
    evidence_duplicate_charge_id,

    -- Strings
    balance_transaction,
    currency,
    evidence_access_activity_log,
    evidence_billing_address,
    evidence_cancellation_policy,
    evidence_cancellation_policy_disclosure,
    evidence_cancellation_rebuttal,
    evidence_customer_communication,
    evidence_customer_email_address,
    evidence_customer_name,
    evidence_customer_purchase_ip,
    evidence_customer_signature,
    evidence_duplicate_charge_documentation,
    evidence_duplicate_charge_explanation,
    evidence_product_description,
    evidence_receipt,
    evidence_refund_policy,
    evidence_refund_policy_disclosure,
    evidence_refund_refusal_explanation,
    evidence_service_date,
    evidence_service_documentation,
    evidence_shipping_address,
    evidence_shipping_carrier,
    evidence_shipping_date,
    evidence_shipping_documentation,
    evidence_shipping_tracking_number,
    evidence_uncategorized_file,
    evidence_uncategorized_text,
    evidence_details_due_by,
    reason,
    status,

    -- Numerics
    amount,
    evidence_details_submission_count,

    -- Booleans
    evidence_details_has_evidence,
    evidence_details_past_due,
    is_charge_refundable,
    is_livemode,

    -- Dates

    -- Timestamps
    created_at

    -- Semi-structured data
from {{ ref('stg_stripe_deel__disputes') }}
