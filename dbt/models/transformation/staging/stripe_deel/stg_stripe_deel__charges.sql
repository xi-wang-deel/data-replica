-- stg_stripe_deel__charges.sql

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
        id as stripe_charge_id,
        balance_transaction_id as stripe_balance_transaction_id,
        bank_account_id as stripe_bank_account_id,
        card_id as stripe_card_id,
        customer_id as stripe_customer_id,
        invoice_id as stripe_invoice_id,
        payment_intent_id as stripe_payment_intent_id,
        payment_method_id as stripe_payment_method_id,
        source_id as stripe_source_id,
        transfer_id as stripe_transfer_id,
        connected_account_id,
        metadata:invoice_id::string as invoice_id,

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
        upper(currency) as currency,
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
        captured as is_captured,
        livemode as is_livemode,
        paid as is_paid,
        refunded as is_refunded,

        -- Dates

        -- Timestamps
        created as created_at

        -- Semi-structured data
    from {{ source('stripe', 'charge') }}
)

select *
from final
