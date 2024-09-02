-- rev_wework_passes_non_eor.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with wework_fees_non_eor as (
    select
        sr.servicereports_id as report_id,
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.description as invoice_description,
        c.contract_id,
        c.contract_oid,
        c.contract_type,
        inv.profile_id,
        te.team_id,
        inv.organization_id,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        --service reports charges will be in this case charged in USD
        'USD' as currency,
        -- should we take the amount from transactions or somewhere else?
        abs(coalesce(sr.amount, tr.amount)) as rev_amount,
        1 as rate,
        1 as fx_risks,
        1 as fx_risk,
        1 as _fx_rate
    from
        {{ ref('stg_deel_public__coworking_accesses') }} as ww
        inner join {{ ref('stg_deel_public__contract') }} as c
            on
                ww.contract_id = c.contract_id
                -- cleaning old mismatched contracts
                and c.contract_id != 530584
        inner join {{ ref('stg_deel_public__service_reports') }} as sr
            on
                ww.coworking_accesses_id = sr.wework_access_id
                -- filtering for wework
                and sr.type = 'wework_access'
                and sr.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        inner join {{ ref('stg_deel_public__invoice') }} as inv
            on
                sr.invoice_id = inv.invoice_id
                and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open', 'credited')
                -- the (inv.processed_at is not null) has been commented out as it would include refunds
                --or (inv.processed_at is not null))
                -- filtering for wework contract_ids (should be redundant given filter above but keeping to be sure)
                and inv.contract_id in (-225, -228, -234, -235)
        left join {{ ref('int_transactions') }} as tr
            on
                tr.invoice_id = inv.invoice_id
                and (
                    tr.transaction_type = 'pay_out'
                    or tr.transaction_type is null
                )
        inner join {{ ref('stg_deel_public__teams') }} as te
            on
                coalesce(c.team_id, tr.team_id, inv.team_id) = te.team_id
    group by all
),

final as (
    select
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        root_invoice_id,
        contract_id,
        contract_type,
        contract_oid,
        invoice_description,
        profile_id,
        team_id,
        organization_id,
        paid_at,
        issued_at,
        status,
        currency,
        'wework' as type,
        rev_amount,
        fx_risks,
        fx_risk,
        1 as fx_rate,
        rev_amount as amount_usd
    from
        wework_fees_non_eor
)

select *
from final
