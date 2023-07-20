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

hofy_fees_non_eor as (
    select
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
        abs(coalesce(tr.amount, sr.amount)) as rev_amount, --adding amounts from service_reports when we don't have a transaction
        coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate
    from
           {{ ref('stg_deel_public__hofy_equipment') }} he

            join {{ date_snapshot('contract_snapshot', 'contract_id') }} c
                on he.contract_id = c.contract_id
                -- cleaning old mismatched contracts
                    and c.contract_id not in (526984, 536055)

            join {{ ref('stg_deel_public__service_reports') }} sr
                on he.hofy_equipment_id = sr.hofy_equipment_id
                -- filtering for hofy
                    and sr.type = 'hofy_equipment'
                    and sr.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')

            join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv
                on sr.invoice_id = inv.invoice_id
                    and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
                    -- the (inv.processed_at is not null) has been commented out as it would include refunds
                    --or (inv.processed_at is not null))
                -- filtering for hofy contract_ids (should be redundant given filter above but keeping to be sure)
                    and inv.contract_id in (-224, -227)

            left join {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr --adding left join to bring the invoices not paid without transactions
                on tr.invoice_id = inv.invoice_id
                    and (tr.transaction_type = 'pay_out'
                        or tr.transaction_type is null) --once we are adding pending and open, there is no transaction for them

            -- cannot join because the team_id from the
            join {{ date_snapshot('teams_snapshot', 'team_id') }} te
                on coalesce(c.team_id, tr.team_id, inv.team_id) = te.team_id
                    and te.organization_id != 34305
    group by
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19
)

select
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
    hfne.rev_amount,
    hfne.rate,
    hfne.fx_risks,
    hfne.fx_risk,
    hfne._fx_rate,
    c.fx_rate_from_forex,
    iff(hfne.currency not like 'USD%' and hfne.rate = 1, c.fx_rate_from_forex, hfne._fx_rate) as fx_rate,
    hfne.rev_amount / iff(hfne.currency not like 'USD%' and hfne.rate = 1, c.fx_rate_from_forex, hfne._fx_rate) as amount_usd
from
    hofy_fees_non_eor hfne
    left join conversion c
        on hfne.currency = c.to_currency
        and hfne.paid_at::date = c.conversion_date
