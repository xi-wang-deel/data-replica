-- rev_travel_insurance_upfront_subs_service_report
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

dates as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('int_date') }}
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

service_reports as (
    select
        servicereports_id as report_id,
        travel_insurance_id,
        invoice_id,
        amount / 12 as travel_insurance_upfront_monthly_fee  -- monthly amount for annual
    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in ('travel_insurance_annual_subscription_fee')
        and status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
),

invoices as (
    select
    --invoice info block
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
        currency_rates,
        --subscriptions semi annual periods
        date_trunc('month', issued_at) as start_month,
        date_trunc('month', issued_at) + interval '11 month' as end_month --11 months considering the first month is counted in start month
    from {{ ref('stg_deel_public__invoice') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open', 'credited')
        and contract_id in (-234, -235, -240, -252)
        and type in ('EOR_MANAGEMENT_FEE', 'PAYMENT')
),


travel_insurance as (
    select
        dd.date_month as recognition_month,
        sr.report_id,
        coalesce(tr.transaction_id, inv.transaction_id) as transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.invoice_description,
        c.contract_id,
        c.contract_oid,
        c.contract_type,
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
        sr.travel_insurance_upfront_monthly_fee
    from
        {{ ref('stg_deel_public__travel_insurances') }} as ti
        inner join {{ ref('stg_deel_public__contract') }} as c
            on ti.contract_id = c.contract_id
            -- cleaning old mismatched contracts
            and c.contract_id not in (526984, 536055)
        inner join service_reports as sr
            on ti.travel_insurance_id = sr.travel_insurance_id
        inner join invoices as inv
            on sr.invoice_id = inv.invoice_id
        left join transactions as tr
            on try_to_number(tr.item_id) = inv.invoice_id
        inner join {{ ref('stg_deel_public__teams') }} as te
            on
                coalesce(c.team_id, inv.team_id) = te.team_id
                and te.organization_id != 34305
        inner join dates as dd
            on dd.date_month between inv.start_month and inv.end_month
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ti.report_id', 'ti.transaction_id', 'ti.recognition_month']) }} as unique_key,
        ti.recognition_month,
        ti.report_id,
        ti.transaction_id,
        ti.invoice_id,
        ti.invoice_oid,
        ti.root_invoice_id,
        ti.contract_id,
        ti.contract_type,
        ti.contract_oid,
        ti.invoice_description,
        ti.profile_id,
        ti.team_id,
        ti.organization_id,
        ti.paid_at,
        ti.issued_at,
        ti.status,
        ti.currency,
        'travel_insurance' as type,
        ti.travel_insurance_upfront_monthly_fee,
        ti.rate,
        ti.fx_risks,
        ti.fx_risk,
        ti._fx_rate,
        c.fx_rate_from_forex,
        iff(ti.currency not like 'USD%' and ti.rate = 1, c.fx_rate_from_forex, ti._fx_rate) as fx_rate,
        ti.travel_insurance_upfront_monthly_fee
        / iff(ti.currency not like 'USD%' and ti.rate = 1, c.fx_rate_from_forex, ti._fx_rate) as travel_insurance_upfront_monthly_fee_usd
    from
        travel_insurance as ti
        left join conversion as c
            on
                ti.currency = c.to_currency
                and ti.paid_at::date = c.conversion_date
)

select *
from final
