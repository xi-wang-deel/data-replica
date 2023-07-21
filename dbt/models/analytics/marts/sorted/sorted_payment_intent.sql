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
    payment_intent_id,
    connected_account_id,
    last_payment_error_source_id,
    last_payment_error_charge_id,
    payment_method_id,
    customer_id,
    source_id,

    -- Strings
    application,
    currency,
    description,
    last_payment_error_type,
    last_payment_error_code,
    last_payment_error_decline_code,
    last_payment_error_doc_url,
    last_payment_error_message,
    last_payment_error_param,

    -- Numerics
    amount,
    amount_capturable,
    amount_received,
    application_fee_amount,
    cancellation_reason,
    capture_method,
    confirmation_method,
    on_behalf_of,
    receipt_email,
    statement_descriptor,
    status,
    transfer_data_destination,
    transfer_group,


    -- Booleans
    is_livemode,

    -- Dates

    -- Timestamps
    canceled_at,
    created_at

    -- Semi-structured data

from {{ ref('stg_stripe_sorted__payment_intent') }}
