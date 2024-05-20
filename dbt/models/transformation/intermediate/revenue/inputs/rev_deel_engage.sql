-- rev_deel_engage.sql
{{
  config(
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

service_reports as (
    select
        servicereports_id as report_id,
        travel_insurance_id,
        invoice_id,
        amount as deel_engage_fee
    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in ('engage_monthly_subscription_fee')
        and status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
),

invoices as (
    select
        invoice_id,
        invoice_oid,
        root_invoice_id,
        description as invoice_description,
        transaction_id,
        profile_id,
        organization_id,
        paid_at,
        team_id,
        issued_at,
        status,
        currency_rates
    from {{ ref('stg_deel_public__invoice') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open', 'credited')
        and contract_id in (-236)
        and type in ('PAYMENT')
),

transactions as (
    select
        transaction_id,
        currency,
        transaction_type,
        item_id
    from {{ ref('stg_deel_public__transactions') }}
    where
        transaction_type = 'pay_out'
        or transaction_type is null
),

deel_engage as (
    select
        sr.report_id,
        coalesce(tr.transaction_id, inv.transaction_id) as transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.invoice_description,
        null as contract_id,
        null as contract_oid,
        null as contract_type,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        'USD' as currency, --service reports just works in USD
        coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38, 8) as fx_risks,
        inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        sr.deel_engage_fee
    from
        service_reports as sr
        inner join invoices as inv
            on sr.invoice_id = inv.invoice_id
        left join transactions as tr
            on try_to_number(tr.item_id) = inv.invoice_id
        left join {{ ref('stg_deel_public__teams') }} as te
            on inv.team_id = te.team_id
),

final as (
    select
        de.report_id,
        de.transaction_id,
        de.invoice_id,
        de.invoice_oid,
        de.root_invoice_id,
        de.contract_id,
        de.contract_type,
        de.contract_oid,
        de.invoice_description,
        de.profile_id,
        de.team_id,
        de.organization_id,
        de.paid_at,
        de.issued_at,
        de.status,
        de.currency,
        'deel_engage' as type,
        de.deel_engage_fee,
        de.rate,
        de.fx_risks,
        de.fx_risk,
        de._fx_rate,
        c.fx_rate_from_forex,
        iff(de.currency not like 'USD%' and de.rate = 1, c.fx_rate_from_forex, de._fx_rate) as fx_rate,
        de.deel_engage_fee / iff(de.currency not like 'USD%' and de.rate = 1, c.fx_rate_from_forex, de._fx_rate) as deel_engage_fee_usd
    from
        deel_engage as de
        left join conversion as c
            on
                de.currency = c.to_currency
                and de.paid_at::date = c.conversion_date
)

select *
from final
