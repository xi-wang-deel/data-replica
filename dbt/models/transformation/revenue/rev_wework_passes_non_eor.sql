-- rev_wework_passes_non_eor.sql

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

wework_fees_non_eor as (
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
        tr.currency,

        -- should we take the amount from transactions or somewhere else?
        abs(coalesce(sr.amount, tr.amount)) as rev_amount,
        coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate
    from
       {{ ref('stg_deel_public__wework_access') }} ww
        join {{ ref('stg_deel_public__contract') }} c
            on ww.contract_id = c.contract_id
            -- cleaning old mismatched contracts
            and c.contract_id != 530584
        join {{ ref('stg_deel_public__service_reports') }} sr
            on ww.wework_id = sr.wework_access_id
            -- filtering for wework
            and sr.type = 'wework_access'
            and sr.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        join {{ ref('stg_deel_public__invoice') }} inv
            on sr.invoice_id = inv.invoice_id
            and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open', 'credited')
                -- the (inv.processed_at is not null) has been commented out as it would include refunds
                --or (inv.processed_at is not null))
            -- filtering for wework contract_ids (should be redundant given filter above but keeping to be sure)
            and inv.contract_id in (-225, -228, -234, -235)
        left join {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
            on tr.invoice_id = inv.invoice_id
            and (tr.transaction_type = 'pay_out'
                or tr.transaction_type is null)
        join {{ ref('stg_deel_public__teams') }} te
            on coalesce(c.team_id, tr.team_id, inv.team_id) = te.team_id
            and te.organization_id != 34305

    {{ dbt_utils.group_by(21) }}
),

final as (
    select
        wfne.report_id,
        wfne.transaction_id,
        wfne.invoice_id,
        wfne.invoice_oid,
        wfne.root_invoice_id,
        wfne.contract_id,
        wfne.contract_type,
        wfne.contract_oid,
        wfne.invoice_description,
        wfne.profile_id,
        wfne.team_id,
        wfne.organization_id,
        wfne.paid_at,
        wfne.issued_at,
        wfne.status,
        wfne.currency,
        'wework' as type,
        wfne.rev_amount,
        wfne.rate,
        wfne.fx_risks,
        wfne.fx_risk,
        wfne._fx_rate,
        c.fx_rate_from_forex,
        iff(wfne.currency not like 'USD%' and wfne.rate = 1, c.fx_rate_from_forex, wfne._fx_rate) as fx_rate,
        wfne.rev_amount / iff(wfne.currency not like 'USD%' and wfne.rate = 1, c.fx_rate_from_forex, wfne._fx_rate) as amount_usd
    from
        wework_fees_non_eor wfne
        left join conversion c
            on wfne.currency = c.to_currency
            and wfne.paid_at::date = c.conversion_date
)

select *
from final
