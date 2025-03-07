-- fintech_margin_all_payin

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['bi_daily']
) }}

with final as ( --union paid + processing + refund invoices
    select
        mp.invoice_id,
        mp.status,
        mp.type,
        mp.payment_method,
        mp.currency,
        mp.payment_currency,
        mp.provider,
        mp.amount,
        mp.amount_usd,
        mp.payment_amount,
        mp.payment_amount_usd,
        mp.fx_payin_spread_usd,
        mp.payin_provider_fixed_revenue_usd,
        mp.provider_variable_revenue_usd,
        mp.payment_fees_revenue_usd,
        pa.late_payment_fee_revenue_usd,
        mp.service_fees_revenue_usd,
        mp.shield_revenue_usd,
        mp.fintech_revenue_usd,
        mp.issued_at,
        mp.paid_at,
        mp._fivetran_synced

    from {{ ref('fintech__margin_payin') }} as mp
        left join {{ ref('fintech__margin_payin_attributes') }} as pa
            on mp.invoice_id = pa.invoice_id
    where
        unique_invoice_filter = true

    union all

    select
        invoice_id,
        status,
        type,
        payment_method,
        currency,
        payment_currency,
        provider,
        amount,
        amount_usd,
        payment_amount,
        payment_amount_usd,
        fx_payin_spread_usd as fx_payin_spread_usd,
        0 as payin_provider_fixed_revenue_usd,
        0 as provider_variable_revenue_usd,
        0 as payment_fees_revenue_usd,
        0 as late_payment_fee_revenue_usd,
        0 as service_fees_revenue_usd,
        0 as shield_revenue_usd,
        fintech_revenue_usd - coalesce(fee_usd, 0) as fintech_revenue_usd,
        issued_at,
        paid_at,
        _fivetran_synced

    from {{ ref('fintech_margin_refund_payin') }}
    -- duplications may happen due to issues in the TMS reconciliation process
    -- This model aims to replicate revenue reported by main revenue dashboards, so it's necessary to remove all duplications from it
    qualify
        row_number() over (partition by invoice_id order by paid_at) = 1

)

select * from final
