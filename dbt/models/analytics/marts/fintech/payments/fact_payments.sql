-- fact_payments.sql

{{
  config(
    materialized = 'view',
    unique_key = 'payment_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

select
    -- IDs
    payment_id,
    payment_request_id,
    transaction_id,
    provider_ref,
    beneficiary_swift,
    intermediary_swift,
    method_id,
    method_uuid,
    paysend_global_id,
    jpm_ach_trace_id,

    -- Strings
    status,
    provider,
    country,
    currency,
    to_currency,
    fx_rate_currency,
    settlement_currency,
    legal_type,
    uetr,
    error_message,

    -- Numerics
    fx_rate_usd,
    amount,
    to_currency_amount,
    amount_usd,
    settlement_amount,
    settlement_amount_usd,
    fees_exchange_fixed,
    fees_exchange_variable,
    fees_exchange_total,
    fees_fx_spread,
    fees_provider_fixed,
    fees_provider_variable,
    fees_provider_cost_transaction,
    fees_provider_cross_border,
    fees_user_rate,
    funds_distribution,

    -- Booleans
    is_error,
    has_retry_new_method,
    is_successful_retry,
    is_successful_retry_new_bank_details,

    -- Dates

    -- Timestamps
    first_succeeded_at,
    last_succeeded_at,
    first_failed_at,
    first_eta_at,
    last_eta_at,
    created_at,
    updated_at

    -- Semi-structured data
from {{ ref('int_payments') }}
