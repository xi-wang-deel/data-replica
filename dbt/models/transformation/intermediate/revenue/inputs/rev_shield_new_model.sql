-- rev_shield_new_model

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 5
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

shield_invoices as (
    select
        hr.hourly_report_id as report_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.contract_id as msa_contract_id,
        inv.status as invoice_status,
        inv.amount as invoice_amount,
        inv.currency as invoice_currency,
        inv.transaction_id,
        inv.currency as contract_currency,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.currency_rates,
        inv.paid_at,
        inv.issued_at,
        hr.currency as invoice_item_currency,
        -- hr.shield_source_invoice_id,  -- Invoice 3583087 has more than one id. That creates dups in revenue
        hr.shield_source_contract_id,
        iff(
            inv.currency_rates['rates'][hr.currency] is null
            and hr.currency like 'USD%', 1, inv.currency_rates['rates'][hr.currency]::numeric(38, 8)
        ) as rate,
        inv.currency_rates['risks'][hr.currency]::numeric(38, 8) as fx_risks,
        inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as fx_rate_from_invoice,
        sum(hr.total) as management_fee
    from
        {{ ref('stg_deel_public__invoice') }} as inv
        inner join {{ ref('stg_deel_public__contract') }} as c
            on
                inv.contract_id = c.contract_id
                and c.contract_type = 'shield_msa'
        inner join {{ ref('stg_deel_public__hourly_report') }} as hr
            on hr.invoice_id = inv.invoice_id
    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid')
        and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')
        and hr.type = 'management_fee'
    group by all
),

final as (
    select
        si.report_id::number(38, 0) as report_id,
        si.transaction_id,
        si.invoice_id,
        si.invoice_oid,
        si.invoice_amount,
        si.paid_at,
        si.issued_at,
        si.invoice_currency,
        si.msa_contract_id,
        si.invoice_status,
        si.contract_currency,
        si.profile_id,
        si.team_id,
        si.organization_id,
        si.shield_source_contract_id,
        -- si.shield_source_invoice_id,
        si.invoice_item_currency,
        fxt.fx_rate_from_forex,
        coalesce(si.fx_rate_from_invoice, fxt.fx_rate_from_forex, si.rate) as fx_rate,
        si.management_fee,
        round(si.management_fee / coalesce(si.fx_rate_from_invoice, fxt.fx_rate_from_forex, si.rate), 2) as management_fee_usd
    from
        shield_invoices as si
        left join conversion as fxt
            on
                si.invoice_item_currency = fxt.to_currency
                and fxt.conversion_date = si.paid_at::date
)

select *
from final
