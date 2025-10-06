--rev_us_payroll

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

invoices as (
    select
        i.*,
        ia.transformed_contractor_profile_id
    from {{ ref('int_child_invoices') }} as i
        left join {{ ref('int_invoice_attributes') }} as ia
            on i.invoice_id = ia.invoice_id
),

payroll_invoices as (
    select
        sr.servicereports_id as report_id,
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
        1 as rate, --all US Payroll invoices works in USD
        rate * (1 + coalesce(inv.invoice_fx_risks, inv.invoice_fx_risk, 0)) as fx_rate_from_invoice,
        'USD' as invoice_item_currency,
        sr.contract_id as invoice_item_contract,
        sr.type as invoice_item_type,
        sr.description as invoice_item_description,
        sum(iff(sr.type = 'us_payroll_platform_fee', sr.amount, 0)) as us_payroll_platform_fee,
        sum(iff(sr.type = 'us_payroll_payroll_registration_setup_fee', sr.amount, 0)) as us_payroll_payroll_registration_setup_fee,
        sum(iff(sr.type = 'us_payroll_franchise_registration_setup_fee', sr.amount, 0)) as us_payroll_franchise_registration_setup_fee

    from
        invoices as inv
        inner join {{ ref('stg_deel_public__service_reports') }} as sr
            on inv.invoice_id = sr.invoice_id
    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid')
        and inv.type in ('US_PAYROLL')
        and sr.type in ('us_payroll_platform_fee', 'us_payroll_payroll_registration_setup_fee', 'us_payroll_franchise_registration_setup_fee')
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
    pi.us_payroll_platform_fee,
    round(pi.us_payroll_platform_fee / c_fx_rate, 2) as us_payroll_platform_fee_usd,
    pi.us_payroll_payroll_registration_setup_fee,
    round(pi.us_payroll_payroll_registration_setup_fee / c_fx_rate, 2) as us_payroll_payroll_registration_setup_fee_usd,
    pi.us_payroll_franchise_registration_setup_fee,
    round(pi.us_payroll_franchise_registration_setup_fee / c_fx_rate, 2) as us_payroll_franchise_registration_setup_fee_usd

from
    payroll_invoices as pi
    left join conversion as fxt
        on
            pi.invoice_item_currency = fxt.to_currency
            and fxt.conversion_date = pi.paid_at::date
