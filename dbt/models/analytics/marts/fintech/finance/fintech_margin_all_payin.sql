-- fintech_margin_all_payin

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['bi_daily']
) }}

with final as ( --union paid + processing + refund invoices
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
        fx_payin_spread_usd,
        payin_provider_fixed_revenue_usd,
        provider_variable_revenue_usd,
        payment_fees_revenue_usd,
        late_payment_fee_revenue_usd,
        service_fees_revenue_usd,
        shield_revenue_usd,
        fintech_revenue_usd - coalesce(netx_service_fee_revenue_usd, 0) as fintech_revenue_usd, --the netx revenue recognition date is not the invoice paid_at.
        issued_at,
        paid_at,
        _fivetran_synced

    from {{ ref('fintech__margin_payin') }}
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
