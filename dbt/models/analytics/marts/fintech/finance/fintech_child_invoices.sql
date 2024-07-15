-- fintech_child_invoices.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        invoice_id,
        contract_id,
        contractor_profile_id,
        organization_id,
        parent_invoice_id,
        adjusted_shield_parent_invoice_id,
        contractor_tx_id,
        shield_child_invoice_id,
        shield_parent_invoice_id,
        shield_contract_id,
        -- Strings
        status,
        currency,
        payment_currency,
        type,
        payment_method,
        shield_payment_method,
        provider,
        -- Numerics
        amount,
        amount_usd,
        payment_amount,
        payment_amount_usd,
        exchange_fees,
        fx_rate,
        fx_rate_payment,
        adjustment_vat,
        shield_amount,
        shield_amount_usd,
        deel_shield_fee_lc,
        deel_shield_fee_usd,
        contractor_saas_fees_revenue_lc,
        contractor_service_fees_revenue_lc,
        total_contractor_fees_revenue_lc,
        eor_revenue_lc,
        eor_benefits_admin_revenue_lc,
        eor_benefits_share_revenue_lc,
        eor_collection_fee_revenue_lc,
        eor_off_boarding_revenue_lc,
        eor_cycle_payroll_revenue_lc,
        eor_setup_revenue_lc,
        eor_wet_ink_revenue_lc,
        eor_foreign_currency_revenue_lc,
        total_eor_revenue_lc,
        eor_immigration_services_lc,
        total_revenue_lc,
        amount_diff,
        -- Booleans
        is_amount_consistent,
        is_fee_invoice,
        -- Dates
        -- Timestamps
        issued_at,
        paid_at
        -- Semi-structured data
    from {{ ref('int_fintech_child_invoices') }}
)

select *
from final
