-- int_payments_treasury_transfer_payment.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payment_id',
    schema = 'payments',
    tags = ['hourly']
  )
}}

-- Note, at the current time there are two payment ids (3394105 and 3392151) that have numeric client_ref, but are TMS transfers.
-- ENG is working on correcting this and given these records alphanumeric client_ref.
with final as (
    select
        -- IDs
        payment_id,
        client_ref,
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
        currency,
        to_currency,
        fx_rate_currency,
        settlement_currency,
        bank_data_currency,
        country,
        legal_type,
        account_type,
        payment_type,
        payment_method_aba,
        uetr,

        -- Numerics
        amount,
        settlement_amount,
        fees_exchange_fixed,
        fees_exchange_variable,
        fees_exchange_total,
        fees_fx_spread,
        fees_provider_fixed,
        fees_provider_variable,
        fees_provider_cost_transaction,
        fees_provider_cross_border,
        fees_user_rate,

        -- Booleans
        is_error,
        error_message,
        is_wire,
        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        result,
        fees,
        data,
        exceeded_limits
    from {{ ref('base_deel_payments__payment') }}
    where is_treasury_transfer_payment
)

select *
from final
