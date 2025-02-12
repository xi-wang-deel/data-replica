-- rev_shield_new_model

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 5
with final as (
    select
        hr.hourly_report_id::number(38, 0) as report_id,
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
        hr.service_period,
        coalesce(hr.service_period, inv.issued_at)::date as revenue_date,
        -- hr.shield_source_invoice_id,  -- Invoice 3583087 has more than one id. That creates dups in revenue
        hr.shield_source_contract_id,
        hr.fx_rate,
        sum(hr.total) as management_fee,
        sum(hr.total_usd) as management_fee_usd
    from
        {{ ref('int_child_invoices') }} as inv
        inner join {{ ref('stg_deel_public__contract') }} as c
            on
                inv.contract_id = c.contract_id
                and c.contract_type = 'shield_msa'
        inner join {{ ref('int_hourly_report') }} as hr
            on hr.invoice_id = inv.invoice_id
    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid')
        and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')
        and hr.type = 'management_fee'
    group by all
)

select *
from final
