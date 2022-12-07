{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 28+34
with conversion as (
    select
        fxt.conversion_date::date as created_at_fx,
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as conv_rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
),

fees as (
    select
        inv.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.contract_id,
        inv.description,
        null as real_contract_oid,
        null as real_contract_id,
        inv.profile_id,
        inv.team_id,
        'v1' as version,
        coalesce(inv.paid_at, inv.money_received_at) as paid_at,
        inv.issued_at,
        inv.currency,
        abs(inv.amount) as rev_amount,
        iff(inv.contract_id = -221, 'deel_premium', 'saas_fee') as saas_type,
        ifnull(inv.currency_rates['rates'][inv.currency], 1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][inv.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        te.is_deel_shield
    from
        {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv
        left join {{ date_snapshot('teams_snapshot', 'team_id') }} te
            on inv.team_id = te.team_id
    where
        inv.created_at >= '2019-01-01' and inv.created_at < '2020-08-01'
        and inv.is_paid = true
        and inv.contract_id in (-207, -208)

    union all

    select
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.contract_id,
        inv.description,
        cs.contract_oid as real_contract_oid,
        cs.contract_id as real_contract_id,
        inv.profile_id,
        coalesce(tr.team_id, inv.team_id) as team_id,
        'v2' as version,
        coalesce(inv.paid_at, inv.money_received_at) as paid_at,
        inv.issued_at,
        tr.currency,
        round(abs(tr.amount) /
            iff(count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id) = 0,
                1,
                count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id)),2) as amount_per_contract,
        'saas_fee' as saas_type,
        coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        te.is_deel_shield
    from
        {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
        join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv
            on inv.invoice_id = tr.invoice_id
        left join {{ date_snapshot('teams_snapshot', 'team_id') }} te
            on inv.team_id = te.team_id
        left join {{ date_snapshot('contract_snapshot', 'contract_id') }} cs
            on cs.team_id = te.team_id
            and cs.contract_type not in ('eor', 'employee')
            and ifnull(inv.issued_at, inv.created_at) between cs.effective_date and ifnull(cs.completed_at, '2999-12-12')
    where
        inv.created_at >= '2020-08-01'
        and tr.transaction_type = 'pay_out'
        and inv.is_paid = true
        and inv.contract_id in (-207)
        and inv.contractor_profile_id = -100

    union all

    select
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.contract_id,
        inv.description,
        case
            when inv.contract_id = -208 then trim(split_part(inv.description, 'for contract ', 2))
            when inv.contract_id = -221 then trim(replace(split_part(inv.description, 'for contract ', 2), ' plus remainder of the notice period', ''))
        end as real_contract_oid,
        cs.contract_id as real_contract_id,
        inv.profile_id,
        coalesce(tr.team_id, inv.team_id) as team_id,
        'v2' as version,
        coalesce(inv.paid_at, inv.money_received_at) as paid_at,
        inv.issued_at,
        tr.currency,
        abs(tr.amount) as rev_amount,
        iff(inv.contract_id = -221, 'deel_premium', 'saas_fee') as saas_type,
        coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        te.is_deel_shield
    from
        {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
        join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv
            on inv.invoice_id = tr.invoice_id
        left join {{ date_snapshot('teams_snapshot', 'team_id') }} te
            on coalesce(tr.team_id, inv.team_id) = te.team_id
        left join {{ date_snapshot('contract_snapshot', 'contract_id') }} cs
            on cs.contract_oid = case
                                    when inv.contract_id = -208 then trim(split_part(inv.description, 'for contract ', 2))
                                    when inv.contract_id = -221 then trim(replace(split_part(inv.description, 'for contract ', 2), ' plus remainder of the notice period', ''))
                                end
    where
        inv.created_at >= '2020-08-01'
        and tr.transaction_type = 'pay_out'
        and inv.is_paid = true
        and inv.contract_id in (-208, -221)
        and inv.contractor_profile_id = -100
)

select
    fees.transaction_id,
    fees.invoice_id,
    fees.invoice_oid,
    fees.root_invoice_id,
    fees.contract_id,
    fees.description,
    fees.real_contract_oid,
    fees.real_contract_id,
    fees.profile_id,
    fees.team_id,
    fees.version,
    fees.paid_at,
    coalesce(fc.issued_at, fees.issued_at) as sales_revenue_date, -- coalesce(fc.first_due_date, fc.last_due_date, fees.issued_at) this dates were giving wrong results
    fees.currency,
    fees.saas_type,
    fees._fx_rate,
    iff(fees.currency not like 'USD%' and fees.rate = 1, c.conv_rate, fees._fx_rate) as fx_rate,
    fees.fx_risks,
    fees.fx_risk,
    fees.is_deel_shield,
    fees.rev_amount,
    -- fx_rate exists inside fact_invoices so can't use snowflake alias
    fees.rev_amount / iff(fees.currency not like 'USD%' and fees.rate = 1, c.conv_rate, fees._fx_rate) as amount_usd
from 
    fees
    left join {{ ref('fact_invoices') }} fc
        on fc.invoice_id = fees.root_invoice_id
    left join conversion c
        on fees.currency = c.to_currency
        and fees.paid_at::date = c.created_at_fx