-- rev_eor_split.sql

{{ config(
    materialized = "view",
    schema = "adhoc",
    tags = ["hourly", "revenue"],
    enabled = false
) }}

with invoice_split as (
    select
        i.parent_invoice_id,
        sum(
            case
                when
                    c.contract_type in ('eor', 'employee')
                    or i.type in ('EOR_FIRST_PAYMENT', 'EOR_DEPOSIT', 'SIGNING_BONUS', 'EOR_TERMINATION_OFFCYCLE')
                    then 1
                else 0
            end
        ) as eor,
        count(*) - eor as contractors
    from
        {{ ref('base_invoices') }} as i
        left join {{ ref('int_contracts') }} as c
            on i.contract_id = c.contract_id
    where i.is_parent_invoice = false
    group by 1
),

payin_rev as (
    select
        date_trunc('month', a.revenue_date) as month,
        sum((a.revenue_in_usd * b.eor) / (b.eor + b.contractors)) as payin_fx_eor_rev,
        sum((a.revenue_in_usd * b.contractors) / (b.eor + b.contractors)) as payin_fx_contractor_rev,
        sum(a.revenue_in_usd) as payin_fx_total_rev
    from
        {{ ref('fact_revenues') }} as a
        left join invoice_split as b
            on a.invoice_id = b.parent_invoice_id
    where a.revenue_stream_id in (16)
    group by 1
    order by 1 desc
),

payout_rev as (
    select
        date_trunc('month', a.revenue_date) as month,
        sum(case when p.is_employee = true then a.revenue_in_usd else 0 end) as payout_fx_eor_rev,
        sum(case when p.is_employee = false then a.revenue_in_usd else 0 end) as payout_fx_contractor_rev,
        sum(a.revenue_in_usd) as payout_fx_total_rev
    from
        {{ ref('fact_revenues') }} as a
        left join {{ ref('dim_profile') }} as p
            on a.profile_id = p.profile_id
    where a.revenue_stream_id in (17)
    group by 1
    order by 1 desc
),

total_payin_usd as (
    select
        date_trunc('month', i.issued_at) as month,
        sum(case when c.contract_type in ('eor', 'employee') and i.currency != i.payment_currency then i.amount_usd else 0 end) as eor_fx_usd,
        sum(case when c.contract_type not in ('eor', 'employee') and i.currency != i.payment_currency then i.amount_usd else 0 end)
            as contractor_fx_usd,
        sum(case when i.currency != i.payment_currency then i.amount_usd else 0 end) as total_fx_usd,
        sum(case when c.contract_type in ('eor', 'employee') then i.amount_usd else 0 end) as eor_payin_usd,
        sum(case when c.contract_type not in ('eor', 'employee') then i.amount_usd else 0 end) as contractor_payin_usd,
        sum(i.amount_usd) as total_payin_usd
    from
        {{ ref('fact_invoices') }} as i
        left join {{ ref('int_contracts') }} as c
            on i.contract_id = c.contract_id
    where
        i.is_paid = true
        and i.issued_at is not null
        and i.is_parent_invoice = false
    group by 1
    order by 1 desc
)

select
    a.month,
    a.eor_fx_usd,
    a.contractor_fx_usd,
    a.total_fx_usd,
    a.eor_payin_usd,
    a.contractor_payin_usd,
    a.total_payin_usd,
    b.payin_fx_eor_rev,
    b.payin_fx_contractor_rev,
    b.payin_fx_total_rev,
    c.payout_fx_eor_rev,
    c.payout_fx_contractor_rev,
    c.payout_fx_total_rev
from
    total_payin_usd as a
    left join payin_rev as b
        on a.month = b.month
    left join payout_rev as c
        on a.month = c.month
