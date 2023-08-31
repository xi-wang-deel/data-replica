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
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.contract_id,
        inv.description,
        trim(split_part(inv.description, 'for contract ', 2)) as real_contract_oid,
        cs.contract_id as real_contract_id,
        inv.profile_id,
        coalesce(tr.team_id, inv.team_id) as team_id,
        inv.organization_id,
        coalesce(inv.paid_at, inv.money_received_at) as paid_at,
        inv.issued_at,
        inv.status,
        tr.currency,
        abs(tr.amount) as rev_amount,
        coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric (38, 8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric (38, 8) as fx_risks,
        inv.currency_rates['risk']::numeric (38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate
    from
       {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
        join {{ ref('stg_deel_public__invoice') }} inv
            on inv.invoice_id = tr.invoice_id
        left join {{ ref('stg_deel_public__contract') }} cs
            on cs.contract_oid = trim(split_part(inv.description, 'for contract ', 2))
    where
        tr.transaction_type = 'pay_out'
        and (inv.is_paid = true
            or (inv.status = 'processing'
                and inv.paid_at is not null)
            or (inv.processed_at is not null))
        and inv.contract_id in (-230)
),

final as (
    select
        bc.transaction_id,
        bc.invoice_id,
        bc.invoice_oid,
        bc.root_invoice_id,
        bc.contract_id,
        bc.real_contract_oid,
        bc.description,
        bc.profile_id,
        bc.team_id,
        bc.organization_id,
        bc.paid_at,
        bc.issued_at,
        bc.status,
        bc.currency,
        'background checks' as type,
        bc.rev_amount,
        bc.rate,
        bc.fx_risks,
        bc.fx_risk,
        bc._fx_rate,
        c.fx_rate_from_forex,
        iff(bc.currency not like 'USD%' and bc.rate = 1, c.fx_rate_from_forex, bc._fx_rate) as fx_rate,
        bc.rev_amount / iff(bc.currency not like 'USD%' and bc.rate = 1, c.fx_rate_from_forex, bc._fx_rate) as amount_usd
    from
        background_checks_revenue bc
        left join conversion c
            on bc.currency = c.to_currency
            and bc.paid_at::date = c.conversion_date
    order by 1
)

select *
from final
