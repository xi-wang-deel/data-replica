{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 9
with eor_invoices as (
  select 
    inv.invoice_id,
    inv.contract_id,
    inv.status, 
    inv.transaction_id, 
    ifNull(pi.issued_at, inv.issued_at) as created_at, 
    inv.currency as contract_currency,
    inv.profile_id,
    inv.team_id,
    inv.type invoice_type,
    eor_c.eor_country,
    iff(eor_c.exclusivity_end > ifNull(pi.issued_at, inv.issued_at), 'free', eor_c.eor_type) as eor_type,
    iff(eor_c.exclusivity_end > ifNull(pi.issued_at, inv.issued_at), 0, eor_c.eor_management_commission) as eor_management_commission, -- TODO should be due date from invoice cycle, not issue date
    eor_c.original_eor_management_commission,
    inv.currency_rates as rates,
    pi.invoice_id as reactivated_invoice_id,
    {{ stop_date([{'inv':true}, {'hr':true}, {'pi':true}]) }} as stop_date,
    max({{ dbt_greatest(['inv.dbt_valid_from', 'hr.dbt_valid_from', 'pi.dbt_valid_from']) }}) as valid_from,
    sum(iff(hr.type = 'management_fee', hr.total, 0)) as management_fee,
    sum(ifNull(hr.deel_commission, 0)) as adjustments
  from 
    {{ ref('invoices_snapshot') }} inv
    join {{ active_snapshot('contract_snapshot') }} c
        on inv.contract_id = c.contract_id 
        and c.contract_type = 'eor'
    join {{ ref('base_eor_contracts') }} eor_c
        on eor_c.contract_id = c.contract_id
    left join {{ ref('hourly_report_snapshot') }} hr
        on hr.invoice_id = inv.invoice_id
        and {{ join_snapshots('hr', 'inv') }}
    left join {{ ref('invoices_snapshot') }} pi 
        on pi.reactivated_invoice_id = inv.invoice_id
        and {{ join_snapshots('pi', 'inv') }}
    where 
        inv.status in ('pending','preprocessing','processing','paid','open')
        and inv.type != 'EOR_DEPOSIT'
    group by 
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16
),

 eor as (
    select 
        transaction_id,
        invoice_id,
        invoice_type,
        contract_id,
        contract_currency, 
        created_at,
        profile_id,
        team_id,
        rates,
        object_construct('invoiceId', invoice_id, 'status', status, 'reactivatedInvoiceId', reactivated_invoice_id) as payload,
        eor_country,
        eor_type,
        management_fee,
        eor_management_commission,
        original_eor_management_commission,
        adjustments,
        management_fee * eor_management_commission + adjustments as contract_amount,
        coalesce(rates['rates'][contract_currency], 1)::numeric(38,8) as fx_rate,
        rates['risks'][contract_currency]::numeric(38, 8) as fx_risks,
        rates['risk']::numeric(38, 8) as fx_risk,
        valid_from,
        stop_date
    from eor_invoices
),

conversion as(
    select 
        fxt.conversion_date::date as created_at_fx, 
        fxt.from_currency, 
        fxt.to_currency, 
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
),

eor_conversion as (
    select 
        e.transaction_id, 
        e.invoice_id,
        e.invoice_type,
        e.contract_id,
        e.contract_currency, 
        e.created_at::date as created_at,
        e.profile_id,
        e.team_id,
        e.rates,
        e.eor_country,
        e.eor_type,
        e.management_fee,
        iff(e.rates is null, null, e.management_fee/ e.fx_rate * (1 + coalesce(e.fx_risks, e.fx_risk, 0))) as management_fee_usd,
        e.eor_management_commission,
        e.original_eor_management_commission,
        e.adjustments,
        iff(e.rates is null, null, e.adjustments/ e.fx_rate * (1 + coalesce(e.fx_risks, e.fx_risk, 0))) as adjustments_usd,
        fxt.created_at_fx,
        fxt.to_currency, 
        fxt.rate,
        e.contract_amount,
        iff(e.rates is null, null, e.contract_amount/ e.fx_rate * (1 + coalesce(e.fx_risks, e.fx_risk, 0))) as amount_usd,
        e.valid_from,
        e.stop_date
    from 
        eor e
        left join conversion fxt
            on e.contract_currency = fxt.to_currency 
            and fxt.created_at_fx = e.created_at::date
)

select 
    transaction_id, 
    invoice_id,
    invoice_type,
    contract_id,
    created_at,
    profile_id,
    team_id,
    contract_currency as currency, 
    rates,
    eor_country,
    eor_type,
    round(iff(management_fee_usd is null, management_fee/rate, management_fee_usd), 2) management_fee_usd,
    eor_management_commission,
    original_eor_management_commission,
    round(iff(adjustments_usd is null, adjustments/rate, adjustments_usd), 2) adjustments_usd,
    contract_amount as amount, 
    rate,
    round(iff(amount_usd is null, contract_amount/rate, amount_usd), 2) as amount_usd,
    valid_from,
    stop_date
from eor_conversion
order by 2