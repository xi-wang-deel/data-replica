-- int_fintech_parent_invoices_attributes

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_reconciliation_invoices as (/*load invoice <> financial transaction table*/
    select *
    from {{ ref('int_reconciliation_invoices') }}
),

base_child_invoices as (
    select
        *,
        case
            when contract_id in ('-217')
                then substring(description, position('from Payment', description) + 14, position('from Payment', description) + 21)
        end as outstanding_balance_payment_id
    from {{ ref('int_child_invoices') }}
),

aggregated_payin_revenue as (/* Aggregated revenue per parent invoice */
    select
        coalesce(bi.parent_invoice_id, fr.invoice_id) as parent_invoice_id,
        sum(iff(fr.revenue_stream_id = 76, fr.revenue_in_local_currency, 0)) as late_payment_fee_revenue,
        sum(iff(fr.revenue_stream_id = 76, fr.revenue_in_usd, 0)) as late_payment_fee_revenue_usd,
        sum(iff(fr.revenue_stream_id = 112, fr.revenue_in_local_currency, 0)) as netx_service_fee_revenue,
        sum(iff(fr.revenue_stream_id = 112, fr.revenue_in_usd, 0)) as netx_service_fee_revenue_usd
    from {{ ref('fact_revenues_base') }} as fr
        left join base_child_invoices as bi
            on fr.invoice_id = bi.invoice_id
    where fr.revenue_category = 'Fintech invoice'
    group by all
),

base_tms as (/*tms fee fields converted to usd*/
    select
        *,
        div0(usd_amount, amount) as fx_rate,
        provider_fee_lc * fx_rate as provider_fee_usd,
        issuing_bank_fee_lc * fx_rate as issuing_bank_fee_usd,
        scheme_card_fee_lc * fx_rate as scheme_card_fee_usd
    from {{ ref('stg_deel_treasury__financial_transactions') }}
),

final as (
    select
        -- IDs
        iri.invoice_id,
        -- Strings
        array_agg(bt.card_type) within group (order by bt.direction asc, bt.created_at desc)[0]::string as card_type,
        -- Numerics
        sum(bt.provider_fee_lc) as provider_fee_lc,
        sum(bt.provider_fee_usd) as provider_fee_usd,
        sum(bt.issuing_bank_fee_lc) as issuing_bank_fee_lc,
        sum(bt.issuing_bank_fee_usd) as issuing_bank_fee_usd,
        sum(bt.scheme_card_fee_lc) as scheme_card_fee_lc,
        sum(bt.scheme_card_fee_usd) as scheme_card_fee_usd,
        r.late_payment_fee_revenue,
        r.late_payment_fee_revenue_usd,
        r.netx_service_fee_revenue,
        r.netx_service_fee_revenue_usd
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from int_reconciliation_invoices as iri
        left join base_tms as bt
            on iri.financial_transaction_id = bt.financial_transaction_id
        left join aggregated_payin_revenue as r
            on iri.invoice_id = r.parent_invoice_id
    where
        /*exclude invoices without fees*/
        provider_fee_lc is not null
        or issuing_bank_fee_lc is not null
        or scheme_card_fee_lc is not null
        or card_type is not null
        or late_payment_fee_revenue > 0
        or netx_service_fee_revenue > 0

    group by all
)

select *
from final
