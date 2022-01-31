{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 10
with invoice_data as (
    select distinct
        inv.invoice_id,
        inv.contract_id,
        inv.status,
        inv.transaction_id,
        inv.created_at as invoice_created_at,
        coalesce(inv.issued_at, inv.created_at) as invoice_issued_at,
        inv.paid_at as invoice_paid_at,
        inv.profile_id,
        inv.team_id,
        inv.currency as invoice_currency,
        inv.currency_rates['risks'][inv.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['rates'][inv.currency]::numeric(38,8) as fx_rate,
        sum(iff(hr.type = 'health_benefit', hr.total / inv.currency_rates['rates'][inv.currency]::numeric(38,8), 0)) as health_benefit_usd,
        sum(iff(hr.type = 'pension', hr.total / inv.currency_rates['rates'][inv.currency]::numeric(38,8), 0)) as pension_fee_usd,
        sum(iff(hr.type not in ('health_benefit','pension'), hr.total / inv.currency_rates['rates'][inv.currency]::numeric(38,8), 0)) as health_fee_usd
    from
        {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv
        join {{ date_snapshot('hourly_report_snapshot', 'hourly_report_id') }} hr
            on hr.invoice_id = inv.invoice_id
    where
        inv.status = 'paid' and
        (hr.type in ('health_benefit', 'pension', 'health_insurance_fee') or
        (hr.type = 'other' and hr.description = 'Insruance Fee'))
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
)

select
    inv.invoice_id,
    inv.contract_id,
    inv.status as invoice_status,
    inv.transaction_id,
    inv.invoice_created_at,
    inv.invoice_issued_at,
    inv.invoice_paid_at,
    inv.profile_id,
    inv.team_id,
    inv.invoice_currency,
    inv.fx_risks,
    inv.fx_rate,
    c.contract_oid,
    c.currency as contract_currency,
    cli.name as client_name,
    cli.email as client_email,
    cli.country as client_country,
    es.job_title,
    es.employee_legal_name,
    es.employee_email,
    es.employment_type,
    eor_c.employment_country as employment_country,
    case
        when eor_c.employment_country = 'US'
                 and inv.invoice_issued_at between '2021-06-01' and '2021-09-30'
                 and inv.health_fee_usd = 0
                 and inv.health_benefit_usd > 30 then inv.health_benefit_usd - 30
        else inv.health_benefit_usd
    end as health_benefit_usd,
    case
        when eor_c.employment_country = 'US'
                 and inv.invoice_issued_at between '2021-06-01' and '2021-09-30'
                 and inv.health_benefit_usd > 30 then 30
        else inv.health_fee_usd
    end as health_fee_usd,
    inv.pension_fee_usd
from invoice_data inv
    join {{ date_snapshot('contract_snapshot', 'contract_id') }} c
        on inv.contract_id = c.contract_id
    left join {{ date_snapshot('profile_snapshot', 'profile_id') }} cli
        on cli.profile_id = c.client_profile_id
    join {{ date_snapshot('eor_contract_snapshot', 'eor_contract_id') }} eor_c
        on eor_c.contract_id = c.contract_id
    join {{ date_snapshot('eor_sow_snapshot', 'eor_sow_id') }} es
        on es.eor_contract_id = eor_c.eor_contract_id
        and es.status = 'active'