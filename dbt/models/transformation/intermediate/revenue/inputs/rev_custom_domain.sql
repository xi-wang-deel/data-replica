--rev_custom_domain
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
    )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

invoices as (
    select
        i.*,
        ia.transformed_contractor_profile_id
    from {{ ref('int_child_invoices') }} as i
        left join {{ ref('int_invoice_attributes') }} as ia
            on i.invoice_id = ia.invoice_id
),

custom_domains_invoices as (
    select
        sr.servicereports_id as report_id,
        inv.invoice_id,
        inv.invoice_oid,
        null as contract_id, -- we don't have a contract id once this is a company level service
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
        1 as rate, --all US Payroll invoices works in USD
        rate * (1 + coalesce(inv.invoice_fx_risks, inv.invoice_fx_risk, 0)) as fx_rate_from_invoice,
        'USD' as invoice_item_currency, -- on service reports the amounts are always in usd
        sr.contract_id as invoice_item_contract,
        sr.type as invoice_item_type,
        sr.description as invoice_item_description,
        sum(iff(sr.type = 'domains', sr.amount, 0)) as custom_fee
    from
        invoices as inv
        inner join {{ ref('stg_deel_public__service_reports') }} as sr
            on sr.invoice_id = inv.invoice_id
    where
        (
            inv.is_paid = true
            or (
                inv.status = 'processing'
            )
            or (
                inv.processed_at is not null
            )
        )
        and inv.type in ('PAYMENT')
        and inv.contract_id = -211
        and sr.type in ('domains')
    group by all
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
    fxt.fx_rate_from_forex,
    coalesce(pi.fx_rate_from_invoice, fxt.fx_rate_from_forex) as c_fx_rate,
    pi.custom_fee,
    round(pi.custom_fee / c_fx_rate, 2) as custom_fee_usd
from
    custom_domains_invoices as pi
    left join conversion as fxt
        on
            pi.invoice_item_currency = fxt.to_currency
            and fxt.conversion_date = pi.paid_at::date
