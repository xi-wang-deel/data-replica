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

payroll_invoices as (
  select
    hr.hourly_report_id as report_id,
    inv.invoice_id,
    inv.invoice_oid,
    inv.contract_id,
    inv.currency as invoice_currency,
    inv.transaction_id,
    inv.currency as contract_currency,
    inv.transformed_contractor_profile_id as profile_id,
    inv.team_id,
    inv.organization_id,
    inv.currency_rates,
    inv.paid_at,
    inv.issued_at,
    inv.status,
    iff(inv.currency_rates['rates'][hr.currency] is null and hr.currency like 'USD%', 1, inv.currency_rates['rates'][inv.currency]::numeric(38,8)) as rate,
    inv.currency_rates['risks'][inv.currency]::numeric(38, 8) as fx_risks,
    inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
    rate * (1 + coalesce(fx_risks, fx_risk, 0)) as fx_rate_from_invoice,
    hr.currency as invoice_item_currency,
    hr.contract_id as invoice_item_contract,
    hr.type as invoice_item_type,
    hr.description as invoice_item_description,
    sum(iff(hr.type = 'foreign_currency_contract_fee', hr.total, 0)) as foreign_currency_contract_fee
  from
    {{ ref('fact_invoices') }} as inv
    inner join {{ ref('int_hourly_report') }} as hr
        on hr.invoice_id = inv.invoice_id
    where
        (inv.is_paid = true
        or (inv.status = 'processing')
        or (inv.processed_at is not null))
        and inv.type in ('PAYMENT')

    {{ dbt_utils.group_by(22) }}
)

select
    pi.report_id,
    pi.transaction_id,
    pi.invoice_id,
    pi.invoice_oid,
    pi.contract_id,
    pi.paid_at,
    pi.issued_at,
    pi.status,
    pi.invoice_currency,
    pi.contract_currency,
    pi.profile_id,
    pi.team_id,
    pi.organization_id,
    pi.invoice_item_currency,
    pi.invoice_item_contract,
    pi.invoice_item_type,
    pi.invoice_item_description,
    pi.foreign_currency_contract_fee,
    fxt.fx_rate_from_forex,
    coalesce(pi.fx_rate_from_invoice, fxt.fx_rate_from_forex) as c_fx_rate,
    round(pi.foreign_currency_contract_fee / c_fx_rate, 2) as foreign_currency_contract_fee_usd
from
    payroll_invoices as pi
    left join conversion fxt
        on pi.invoice_item_currency = fxt.to_currency
        and fxt.conversion_date = pi.paid_at::date
