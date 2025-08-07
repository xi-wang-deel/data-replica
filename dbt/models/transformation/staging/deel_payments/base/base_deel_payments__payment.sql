-- base_deel_payments__payment.sql

{{ config(
    materialized = 'table',
    schema = 'deel_payments',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        p.payment_id,
        p.payment_request_id,
        p.is_client_ref_numeric,
        p.client_ref,
        p.transaction_id,
        p.payment_client_ref,
        p.provider_ref,
        p.beneficiary_swift,
        p.intermediary_swift,
        p.method_id,
        p.method_uuid,
        p.paysend_global_id,
        p.jpm_ach_trace_id,

        -- Strings
        p.status,
        p.provider,
        p.currency,
        p.to_currency,
        p.fx_rate_currency,
        p.settlement_currency,
        p.bank_data_currency,
        p.country,
        p.legal_type,
        p.account_type,
        p.payment_type,
        p.payment_method_aba,
        p.uetr,
        m.client_type,

        -- Numerics
        p.amount,
        p.settlement_amount,
        p.fees_exchange_fixed,
        p.fees_exchange_variable,
        p.fees_exchange_total,
        p.fees_fx_spread,
        p.fees_provider_fixed,
        p.fees_provider_variable,
        p.fees_provider_cost_transaction,
        p.fees_provider_cross_border,
        p.fees_user_rate,
        m.funds_distribution,

        -- Booleans
        p.is_error,
        p.error_message,
        p.is_wire,
        iff(m.client_type = 'TREASURY_V1', true, false) as is_treasury_transfer_payment,
        iff(m.client_type = 'GP_V2', true, false) as is_payment_request_part_payment,
        -- Dates

        -- Timestamps
        p.created_at,
        p.updated_at,

        -- Semi-structured data
        p.result,
        p.fees,
        p.data,
        p.exceeded_limits
    from
        {{ ref('stg_deel_payments__payment') }} as p
        left join {{ ref('int_payments_method') }} as m
            on p.method_uuid = m.payment_method_uuid
)

select *
from final
