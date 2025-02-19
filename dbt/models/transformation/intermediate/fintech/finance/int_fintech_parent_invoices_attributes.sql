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
        sum(bt.scheme_card_fee_usd) as scheme_card_fee_usd

        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from int_reconciliation_invoices as iri
        left join base_tms as bt
            on iri.financial_transaction_id = bt.financial_transaction_id
    where
        /*exclude invoices without fees*/
        provider_fee_lc is not null
        or issuing_bank_fee_lc is not null
        or scheme_card_fee_lc is not null
        or card_type is not null

    group by all
)

select *
from final
