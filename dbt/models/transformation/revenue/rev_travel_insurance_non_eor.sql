--rev_travel_insurance_non_eor.sql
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

travel_insurance as (
    select
        hr.hourly_report_id as report_id,
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.description as invoice_description,
        c.contract_id,
        c.contract_oid,
        c.contract_type,
        inv.contractor_profile_id as profile_id,
        te.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        tr.currency,
        hr.total as travel_insurance_fee,
        coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate
    from
           {{ ref('stg_deel_public__travel_insurances') }} ti

            inner join {{ ref('stg_deel_public__contract') }} c
                on ti.contract_id = c.contract_id

            inner join {{ ref('stg_deel_public__service_reports') }} as sr
                on ti.travel_insurance_id = sr.travel_insurance_id

            inner join {{ ref('stg_deel_public__hourly_report') }} as hr
                on hr.service_report_id = sr.servicereports_id

            inner join {{ ref('stg_deel_public__invoice') }} as inv
                on hr.invoice_id = inv.invoice_id
                and inv.status in ('processing', 'paid')

            left join {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
                on tr.invoice_id = inv.invoice_id

            inner join {{ ref('stg_deel_public__teams') }} te
                on coalesce(c.team_id, tr.team_id, inv.team_id) = te.team_id
                and te.organization_id != 34305

    where
        (inv.is_paid = true
            or (inv.status = 'processing')
            or (inv.paid_at is not null))
        and inv.type in ('PAYMENT')
        and hr.invoice_id is not null
        and hr.type = 'travel_insurance_fee'

    {{ dbt_utils.group_by(20) }}
)

select
    ti.report_id,
    ti.transaction_id,
    ti.invoice_id,
    ti.invoice_oid,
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
    ti.travel_insurance_fee,
    ti.rate,
    ti.fx_risks,
    ti.fx_risk,
    ti._fx_rate,
    c.fx_rate_from_forex,
    coalesce(ti.rate, c.fx_rate_from_forex, ti._fx_rate) as fx_rate,
    ti.travel_insurance_fee / coalesce(ti.rate, c.fx_rate_from_forex, ti._fx_rate) as travel_insurance_fee_usd
from
    travel_insurance as ti
    left join conversion c
        on ti.currency = c.to_currency
        and ti.paid_at::date = c.conversion_date
