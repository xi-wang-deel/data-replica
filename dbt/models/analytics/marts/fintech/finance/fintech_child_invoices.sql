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
        contractor_tx_id,
        shield_child_invoice_id,
        shield_parent_invoice_id,
        shield_contract_id,
        -- Strings
        status,
        currency,
        payment_currency,
        payment_method,
        shield_payment_method,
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
        -- Booleans
        -- Dates
        -- Timestamps
        issued_at,
        paid_at
        -- Semi-structured data
    from {{ ref('int_fintech_child_invoices') }}
)

select *
from final
