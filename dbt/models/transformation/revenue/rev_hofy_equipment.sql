{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["hourly", "revenue"]
) }}

-- 40
with conversion as (
    select
        fxt.conversion_date::date as created_at_fx,
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as conv_rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
),

hofy_fees as (
    select
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.description as invoice_description,
        inv.contract_id,
        trim(split_part(inv.description, 'for contract ', 2)) as real_contract_oid,
        cs.contract_id as real_contract_id,
        inv.profile_id,
        tr.team_id,
        inv.paid_at,
        inv.issued_at,
        tr.currency,
        abs(tr.amount) as rev_amount,
        coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate
    from
        {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
        join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv
            on inv.invoice_id = tr.invoice_id
        left join {{ date_snapshot('teams_snapshot', 'team_id') }} te
            on inv.team_id = te.team_id
        left join {{ date_snapshot('contract_snapshot', 'contract_id') }} cs
            on cs.contract_oid = trim(split_part(inv.description, 'for contract ', 2))
    where
        tr.transaction_type = 'pay_out'
        and inv.is_paid = true
        and inv.contract_id in (-224) -- 'Hofy equipment contract'
        and inv.contractor_profile_id = -100
)

select
    hf.transaction_id,
    hf.invoice_id,
    hf.invoice_oid,
    hf.root_invoice_id,
    hf.contract_id,
    hf.real_contract_oid,
    hf.invoice_description,
    hf.profile_id,
    hf.team_id,
    hf.paid_at,
    hf.issued_at,
    hf.currency,
    'hofy' as type,
    hf.rev_amount,
    hf.rate,
    hf.fx_risks,
    hf.fx_risk,
    hf._fx_rate,
    iff(hf.currency not like 'USD%' and hf.rate = 1, c.conv_rate, hf._fx_rate) as fx_rate,
    hf.rev_amount / iff(hf.currency not like 'USD%' and hf.rate = 1, c.conv_rate, hf._fx_rate) as amount_usd
from 
    hofy_fees hf
    left join conversion c
        on hf.currency = c.to_currency
        and hf.paid_at::date = c.created_at_fx