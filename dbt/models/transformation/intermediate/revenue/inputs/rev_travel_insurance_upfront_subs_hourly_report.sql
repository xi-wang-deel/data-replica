-- rev_travel_insurance_upfront_subs_hourly_report
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['daily']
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

hourly_reports as (
    select
        coalesce(hr.hourly_report_id, sr.servicereports_id) as report_id,
        sr.travel_insurance_id,
        hr.invoice_id,
        hr.total / 12 as travel_insurance_upfront_monthly_fee

    from
        {{ ref('stg_deel_public__hourly_report') }} as hr
        left join {{ ref('stg_deel_public__service_reports') }} as sr
            on sr.servicereports_id = hr.service_report_id
    where
        hr.type in ('travel_insurance_annual_subscription_fee')
        and hr.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
),

invoices as (
    select
    --invoice info block
        invoice_id,
        invoice_oid,
        root_invoice_id,
        contract_id,
        description as invoice_description,
        profile_id,
        organization_id,
        paid_at,
        transaction_id,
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
        and type in ('EOR_MANAGEMENT_FEE', 'PAYMENT')
),

travel_insurance as (
    select
        dd.date_month as recognition_month,
        hr.report_id,
        coalesce(tr.transaction_id, inv.transaction_id) as transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.invoice_description,
        inv.contract_id,
        trim(split_part(inv.invoice_description, 'for contract ', 2)) as real_contract_oid,
        c.contract_id as real_contract_id,
        c.contract_type,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        c.currency,
        coalesce(inv.currency_rates['rates'][c.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][c.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        hr.travel_insurance_upfront_monthly_fee
    from
       {{ ref('stg_deel_public__travel_insurances') }} as ti
        inner join {{ ref('stg_deel_public__contract') }} as c
            on ti.contract_id = c.contract_id
        inner join hourly_reports as hr
            on ti.travel_insurance_id = hr.travel_insurance_id
        inner join invoices inv
            on hr.invoice_id = inv.invoice_id
        left join transactions as tr
            on try_to_number(tr.item_id) = inv.invoice_id
        inner join {{ ref('stg_deel_public__teams') }} te
            on coalesce(c.team_id, inv.team_id) = te.team_id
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
        ti.real_contract_oid,
        ti.invoice_description,
        ti.profile_id,
        ti.team_id,
        ti.organization_id,
        ti.paid_at,
        ti.issued_at,
        ti.status, --
        ti.currency,
        'travel_insurance' as type,
        ti.travel_insurance_upfront_monthly_fee,
        ti.rate,
        ti.fx_risks,
        ti.fx_risk,
        ti._fx_rate,
        c.fx_rate_from_forex,
        iff(ti.currency not like 'USD%' and ti.rate = 1, c.fx_rate_from_forex, ti._fx_rate) as fx_rate,
        ti.travel_insurance_upfront_monthly_fee / iff(ti.currency not like 'USD%' and ti.rate = 1, c.fx_rate_from_forex, ti._fx_rate) as travel_insurance_upfront_monthly_fee_usd
    from
        travel_insurance as ti
        left join conversion as c
            on ti.currency = c.to_currency
            and ti.paid_at::date = c.conversion_date
)

    select *
    from final
