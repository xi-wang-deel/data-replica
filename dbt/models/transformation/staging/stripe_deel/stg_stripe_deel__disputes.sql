-- stg_stripe_deel__disputes.sql

{{
  config(
    materialized = 'view',
    schema = 'psps',
    tags = ['psps']
  )
}}

with final as (
    select
        -- IDs
        id as stripe_dispute_id,
        charge_id as stripe_charge_id,
        connected_account_id,
        evidence_duplicate_charge_id,

        -- Strings
        balance_transaction,
        upper(currency) as currency,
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
        livemode as is_livemode,

        -- Dates

        -- Timestamps
        created as created_at

        -- Semi-structured data
    from {{ source('stripe', 'dispute') }}
)

select *
from final
