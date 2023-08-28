-- rev_hofy_equipment.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 40
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

hofy_fees as (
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
        coalesce(inv.currency_rates['rates'][c.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][c.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        sum(abs(hr.total)) as rev_amount
    from
       {{ ref('stg_deel_public__hofy_equipment') }} he
        join {{ ref('stg_deel_public__contract') }} c
            on he.contract_id = c.contract_id
        join {{ ref('stg_deel_public__service_reports') }} sr
            on he.hofy_equipment_id = sr.hofy_equipment_id
        join {{ ref('stg_deel_public__hourly_report') }} hr
            on sr.servicereports_id = hr.service_report_id
                and hr.type = 'hofy_equipment'
                and hr.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        join {{ ref('stg_deel_public__invoice') }} inv
            on hr.invoice_id = inv.invoice_id
                and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open', 'credited')
        left join {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr --adding left join to bring the invoices not paid without transactions
            on tr.invoice_id = inv.invoice_id
                and (tr.transaction_type = 'pay_out'
                    or tr.transaction_type is null)
        join {{ ref('stg_deel_public__teams') }} te
            on inv.team_id = te.team_id
                and te.organization_id != 34305

    {{ dbt_utils.group_by(21) }}
),

final as (
    select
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
        hf.rev_amount,
        hf.rate,
        hf.fx_risks,
        hf.fx_risk,
        hf._fx_rate,
        c.fx_rate_from_forex,
        iff(hf.currency not like 'USD%' and hf.rate = 1, c.fx_rate_from_forex, hf._fx_rate) as fx_rate,
        hf.rev_amount / iff(hf.currency not like 'USD%' and hf.rate = 1, c.fx_rate_from_forex, hf._fx_rate) as amount_usd
    from
        hofy_fees hf
        left join conversion c
            on hf.currency = c.to_currency
            and hf.paid_at::date = c.conversion_date
)

select *
from final
