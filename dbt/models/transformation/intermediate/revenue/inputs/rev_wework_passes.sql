-- rev_wework_passes.sql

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

wework_fees as (
    select
        coalesce(hr.hourly_report_id, sr.servicereports_id) as report_id,
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.description as invoice_description,
        inv.contract_id,
        trim(split_part(inv.description, 'for contract ', 2)) as real_contract_oid,
        c.contract_id as real_contract_id,
        c.contract_type,
        inv.profile_id,
        te.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        c.currency,
        abs(hr.total) as rev_amount,
        coalesce(inv.currency_rates['rates'][c.currency], 1)::numeric(38, 8) as rate,
        inv.currency_rates['risks'][c.currency]::numeric(38, 8) as fx_risks,
        inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate
    from
        {{ ref('stg_deel_public__coworking_accesses') }} as ww
        inner join {{ ref('stg_deel_public__contract') }} as c
            on ww.contract_id = c.contract_id
        inner join {{ ref('stg_deel_public__service_reports') }} as sr
            on ww.coworking_accesses_id = sr.wework_access_id
        inner join {{ ref('stg_deel_public__hourly_report') }} as hr
            on
                sr.servicereports_id = hr.service_report_id
                and hr.type = 'wework_access'
                and hr.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        inner join {{ ref('stg_deel_public__invoice') }} as inv
            on
                hr.invoice_id = inv.invoice_id
                and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open', 'credited')
        left join {{ ref('int_transactions') }} as tr
            on
                tr.invoice_id = inv.invoice_id
                and (
                    tr.transaction_type = 'pay_out'
                    or tr.transaction_type is null
                )
        inner join {{ ref('stg_deel_public__teams') }} as te
            on
                coalesce(tr.team_id, inv.team_id) = te.team_id
    group by all
),

final as (
    select
        wf.report_id,
        wf.transaction_id,
        wf.invoice_id,
        wf.invoice_oid,
        wf.root_invoice_id,
        wf.contract_id,
        wf.contract_type,
        wf.real_contract_oid,
        wf.invoice_description,
        wf.profile_id,
        wf.team_id,
        wf.organization_id,
        wf.paid_at,
        wf.issued_at,
        wf.status,
        wf.currency,
        'wework' as type,
        wf.rev_amount,
        wf.rate,
        wf.fx_risks,
        wf.fx_risk,
        wf._fx_rate,
        c.fx_rate_from_forex,
        iff(wf.currency not like 'USD%' and wf.rate = 1, c.fx_rate_from_forex, wf._fx_rate) as fx_rate,
        wf.rev_amount / iff(wf.currency not like 'USD%' and wf.rate = 1, c.fx_rate_from_forex, wf._fx_rate) as amount_usd
    from
        wework_fees as wf
        left join conversion as c
            on
                wf.currency = c.to_currency
                and wf.paid_at::date = c.conversion_date
)

select *
from final
