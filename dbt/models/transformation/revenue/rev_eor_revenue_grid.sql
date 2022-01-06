{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 10
select 
    inv.invoice_id,
    inv.contract_id,
    hr.type as hr_type,
    inv.status, 
    inv.transaction_id, 
    inv.created_at, 
    inv.paid_at,
    inv.profile_id,
    inv.team_id,
    inv.currency_rates, 
    inv.currency, 
    c.contract_oid,  
    eor_c.employment_country as country,
    inv.currency_rates['risks'][inv.currency]::numeric(38,8) as fx_risks,
    case when eor_c.employment_country = 'US' and inv.currency = 'USD' then
        case hr.type 
            when 'health_benefit' then 30
            when 'pension' then 15
        end
    end as amount_usd
from
    {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv 
    join {{ date_snapshot('contract_snapshot', 'contract_id') }} c 
        on inv.contract_id = c.contract_id
    join {{ date_snapshot('eor_contract_snapshot', 'eor_contract_id') }} eor_c 
        on eor_c.contract_id = c.contract_id
    join {{ date_snapshot('hourly_report_snapshot', 'hourly_report_id') }} hr
        on hr.invoice_id = inv.invoice_id
where 
    inv.status = 'paid'
    and hr.type in ('pension', 'health_benefit')