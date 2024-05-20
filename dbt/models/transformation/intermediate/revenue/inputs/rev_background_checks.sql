-- rev_background_checks.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

background_checks_revenue as (
    select
        trans.transaction_id,
        invoice.invoice_id,
        invoice.invoice_oid,
        invoice.root_invoice_id,
        invoice.contract_id,
        invoice.description,
        trim(split_part(invoice.description, 'for contract ', 2)) as real_contract_oid,
        contract.contract_id as real_contract_id,
        invoice.profile_id,
        coalesce(trans.team_id, invoice.team_id) as team_id,
        invoice.organization_id,
        coalesce(invoice.paid_at, invoice.money_received_at) as paid_at,
        invoice.issued_at,
        invoice.status,
        trans.currency,
        abs(trans.amount) as rev_amount,
        coalesce(invoice.currency_rates['rates'][trans.currency], 1)::numeric(38, 8) as rate,
        invoice.currency_rates['risks'][trans.currency]::numeric(38, 8) as fx_risks,
        invoice.currency_rates['risk']::numeric(38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate
    from
        {{ ref('int_transactions') }} as trans
        inner join {{ ref('stg_deel_public__invoice') }} as invoice
            on invoice.invoice_id = trans.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as contract
            on contract.contract_oid = trim(split_part(invoice.description, 'for contract ', 2))
    where
        trans.transaction_type = 'pay_out'
        and (
            invoice.is_paid = true
            or (
                invoice.status = 'processing'
                and invoice.paid_at is not null
            )
            or (invoice.processed_at is not null)
        )
        and invoice.contract_id in (-230, -243)
),

final as (
    select
        background.transaction_id,
        background.invoice_id,
        background.invoice_oid,
        background.root_invoice_id,
        background.contract_id,
        background.real_contract_oid,
        background.description,
        background.profile_id,
        background.team_id,
        background.organization_id,
        background.paid_at,
        background.issued_at,
        background.status,
        background.currency,
        'background checks' as type,
        background.rev_amount,
        background.rate,
        background.fx_risks,
        background.fx_risk,
        background._fx_rate,
        convers.fx_rate_from_forex,
        iff(background.currency not like 'USD%' and background.rate = 1, convers.fx_rate_from_forex, background._fx_rate) as fx_rate,
        div0(
            background.rev_amount,
            iff(background.currency not like 'USD%' and background.rate = 1, convers.fx_rate_from_forex, background._fx_rate)
        ) as amount_usd
    from
        background_checks_revenue as background
        left join conversion as convers
            on
                background.currency = convers.to_currency
                and background.paid_at::date = convers.conversion_date
    order by 1
)

select *
from final
