-- rev_hofy_upfront_subs_hourly_report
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
        sr.hofy_equipment_id,
        hr.invoice_id,
        hr.total / 6 as hofy_upfront_monthly_fee

    from
        {{ ref('stg_deel_public__hourly_report') }} as hr
        left join {{ ref('stg_deel_public__service_reports') }} as sr
            on sr.servicereports_id = hr.service_report_id
    where
        hr.type in ('hofy_equipment_semiannual_subscription_fee')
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
        date_trunc('month', issued_at) + interval '5 month' as end_month --5 months considering the first month is counted in start month
    from {{ ref('stg_deel_public__invoice') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and type in ('EOR_MANAGEMENT_FEE', 'PAYMENT')
        and organization_id != 3536 --excluding deel hq
),

hofy_fees as (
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
        hr.hofy_upfront_monthly_fee as hofy_upfront_monthly_fee
    from
       {{ ref('stg_deel_public__hofy_equipment') }} as he
        inner join {{ ref('stg_deel_public__contract') }} as c
            on he.contract_id = c.contract_id
        inner join hourly_reports as hr
            on he.hofy_equipment_id = hr.hofy_equipment_id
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
       {{ dbt_utils.generate_surrogate_key(['hf.report_id', 'hf.transaction_id', 'hf.recognition_month']) }} as unique_key,
        hf.recognition_month,
        hf.report_id,
        hf.transaction_id,
        hf.invoice_id,
        hf.invoice_oid,
        hf.root_invoice_id,
        hf.contract_id,
        hf.contract_type,
        hf.real_contract_oid,
        hf.invoice_description,
        hf.profile_id,
        hf.team_id,
        hf.organization_id,
        hf.paid_at,
        hf.issued_at,
        hf.status,
        hf.currency,
        'hofy' as type,
        hf.hofy_upfront_monthly_fee,
        hf.rate,
        hf.fx_risks,
        hf.fx_risk,
        hf._fx_rate,
        c.fx_rate_from_forex,
        iff(hf.currency not like 'USD%' and hf.rate = 1, c.fx_rate_from_forex, hf._fx_rate) as fx_rate,
        hf.hofy_upfront_monthly_fee / iff(hf.currency not like 'USD%' and hf.rate = 1, c.fx_rate_from_forex, hf._fx_rate) as hofy_upfront_monthly_fee_usd
    from
        hofy_fees as hf
        left join conversion as c
            on hf.currency = c.to_currency
            and hf.paid_at::date = c.conversion_date
)

    select *
    from final
