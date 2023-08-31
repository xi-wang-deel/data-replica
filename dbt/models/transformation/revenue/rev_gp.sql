-- rev_gp.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 36 (Platform fee) + 45
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

gp_invoices as (
  select
    hr.hourly_report_id::number(38,0) as report_id,
    inv.invoice_id,
    inv.invoice_oid,
    inv.contract_id,
    inv.currency as invoice_currency,
    inv.transaction_id,
    inv.currency as contract_currency,
    inv.profile_id,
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
    hr.contract_id::number(38,0) as invoice_item_contract,
    hr.type as invoice_item_type,
    hr.description as invoice_item_description,
    hr.total as gp_fee
  from
    {{ ref('stg_deel_public__invoice') }} inv
    join {{ ref('stg_deel_public__hourly_report') }} hr
        on hr.invoice_id = inv.invoice_id
    where
        (inv.is_paid = true
        or (inv.status = 'processing')
        or (inv.processed_at is not null))
        and inv.type in ('GLOBAL_PAYROLL_FEES')
),

final as (
    select
        si.report_id,
        si.transaction_id,
        si.invoice_id,
        si.invoice_oid,
        si.contract_id,
        si.paid_at,
        si.issued_at,
        si.status,
        si.invoice_currency,
        si.contract_currency,
        si.profile_id,
        si.team_id,
        si.organization_id,
        si.invoice_item_currency,
        si.invoice_item_contract,
        si.invoice_item_type,
        si.invoice_item_description,
        si.gp_fee,
        fxt.fx_rate_from_forex,
        coalesce(si.fx_rate_from_invoice, fxt.fx_rate_from_forex) as c_fx_rate,
        round(si.gp_fee / c_fx_rate, 2) as gp_fee_usd
    from
        gp_invoices si
        left join conversion fxt
            on si.invoice_item_currency = fxt.to_currency
            and fxt.conversion_date = si.paid_at::date
)

select *
from final
