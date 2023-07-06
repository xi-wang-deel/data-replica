-- sorted_payment_intent.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'stripe_sorted',
    tags = ['sorted','hourly']
  )
}}

select

    -- IDs
    pi.payment_intent_id,
    pi.connected_account_id,
    pi.last_payment_error_source_id,
    pi.last_payment_error_charge_id,
    pi.payment_method_id,
    pi.customer_id,
    pi.source_id,

    -- Strings
    pi.payment_method_types,
    pi.application,
    pi.currency,
    pi.description,
    pi.last_payment_error_type,
    pi.last_payment_error_code,
    pi.last_payment_error_decline_code,
    pi.last_payment_error_doc_url,
    pi.last_payment_error_message,
    pi.last_payment_error_param,

    -- Numerics
    pi.amount,
    pi.amount_capturable,
    pi.amount_received,
    pi.application_fee_amount,
    pi.cancellation_reason,
    pi.capture_method,
    pi.confirmation_method,
    pi.on_behalf_of,
    pi.receipt_email,
    pi.statement_descriptor,
    pi.status,
    pi.transfer_data_destination,
    pi.transfer_group,


    -- Booleans
    pi.is_livemode,

    -- Dates

    -- Timestamps
    pi.canceled_at,
    pi.created_at

    -- Semi-structured data

from {{ ref('stg_stripe_sorted__payment_intent') }} as pi
