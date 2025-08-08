--rev_hofy_upfront_subs_service_report.sql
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
        hofy_equipment_id,
        invoice_id,
        amount / 6 as hofy_upfront_monthly_fee  -- monthly amount for semi annual
    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in ('hofy_equipment_semiannual_subscription_fee')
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
        date_trunc('month', issued_at) + interval '5 month' as end_month --5 months considering the first month is counted in start month
    from {{ ref('stg_deel_public__invoice') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and contract_id in (-224, -227, -234, -235)
        and type in ('EOR_MANAGEMENT_FEE', 'PAYMENT')
        and organization_id != 3536 --excluding deel hq
),


hofy_fees_non_eor as (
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
        coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        sr.hofy_upfront_monthly_fee
    from
       {{ ref('stg_deel_public__hofy_equipment') }} as he
        inner join {{ ref('stg_deel_public__contract') }} as c
            on he.contract_id = c.contract_id
            -- cleaning old mismatched contracts
                and c.contract_id not in (526984, 536055)
        inner join service_reports as sr
            on he.hofy_equipment_id = sr.hofy_equipment_id
        inner join invoices as inv
            on sr.invoice_id = inv.invoice_id
        left join transactions tr
            on try_to_number(tr.item_id) = inv.invoice_id
        inner join {{ ref('stg_deel_public__teams') }} as te
            on coalesce(c.team_id, inv.team_id) = te.team_id
                and te.organization_id != 34305
        inner join dates as dd
            on dd.date_month between inv.start_month and inv.end_month
),

final as (
    select
       {{ dbt_utils.generate_surrogate_key(['hfne.report_id', 'hfne.transaction_id', 'hfne.recognition_month']) }} as unique_key,
        hfne.recognition_month,
        hfne.report_id,
        hfne.transaction_id,
        hfne.invoice_id,
        hfne.invoice_oid,
        hfne.root_invoice_id,
        hfne.contract_id,
        hfne.contract_type,
        hfne.contract_oid,
        hfne.invoice_description,
        hfne.profile_id,
        hfne.team_id,
        hfne.organization_id,
        hfne.paid_at,
        hfne.issued_at,
        hfne.status,
        hfne.currency,
        'hofy' as type,
        hfne.hofy_upfront_monthly_fee,
        hfne.rate,
        hfne.fx_risks,
        hfne.fx_risk,
        hfne._fx_rate,
        c.fx_rate_from_forex,
        iff(hfne.currency not like 'USD%' and hfne.rate = 1, c.fx_rate_from_forex, hfne._fx_rate) as fx_rate,
        hfne.hofy_upfront_monthly_fee / iff(hfne.currency not like 'USD%' and hfne.rate = 1, c.fx_rate_from_forex, hfne._fx_rate) as hofy_upfront_monthly_fee_usd
    from
        hofy_fees_non_eor as hfne
        left join conversion as c
            on hfne.currency = c.to_currency
            and hfne.paid_at::date = c.conversion_date
)

select *
from final
