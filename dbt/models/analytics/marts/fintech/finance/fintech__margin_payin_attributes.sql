-- fintech__margin_payin_attributes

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
        -- Strings
        card_type,
        -- Numerics
        provider_fee_lc,
        provider_fee_usd,
        issuing_bank_fee_lc,
        issuing_bank_fee_usd,
        scheme_card_fee_lc,
        scheme_card_fee_usd,
        late_payment_fee_revenue,
        late_payment_fee_revenue_usd,
        netx_service_fee_revenue,
        netx_service_fee_revenue_usd
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from {{ ref('int_fintech_parent_invoices_attributes') }}
)

select *
from final
