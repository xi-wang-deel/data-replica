-- fintech_child_invoices_shield.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        invoice_id,
        parent_invoice_id,
        contract_id,
        shield_child_invoice_id, --invoice to remove from int_fintech_child_invoices
        shield_parent_invoice_id,
        adjusted_parent_invoice_id,
        shield_contract_id,
        extra_shield_source_contract_id,
        shield_deposit_refund_id,
        credit_note_invoice_id,
        shield_credit_note_invoice_id,
        refund_statement_invoice_id,
        -- Strings
        type,
        payment_method,
        shield_payment_method,
        status,
        shield_status,
        refund_status,
        description,
        deposit_refund_source,
        -- Numerics
        amount,
        amount_usd,
        shield_amount,
        shield_amount_usd,
        total_shield_service_usd,
        total_shield_service_lc,
        total_shield_deposit_usd,
        total_shield_deposit_lc,
        total_shield_refund_usd,
        total_shield_refund_lc,
        others_hourly_amount_usd,
        others_hourly_amount_lc,
        deel_shield_fee_lc,
        deel_shield_fee_usd,
        credit_note_amount,
        credit_note_amount_usd,
        shield_credit_note_amount,
        shield_credit_note_amount_usd,
        count_shield_child_invoice,
        rn_count_shield_child_invoice,
        deel_shield_extra_fee_lc,
        deel_shield_extra_fee_usd,

        -- Booleans
        refunded_off_platform,
        has_deposit_refund,
        -- Dates
        -- Timestamps
        issued_at,
        paid_at,
        shield_issued_at,
        shield_paid_at,
        payment_processed_at

    from {{ ref('int_fintech_child_invoices_shield') }}
)

select *
from final
