-- rev_fx_pay_in_spread.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 16
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

refunded_input as (
    select
        ri.root_invoice_id,
        round(sum(ri.child_invoice_exchange_fees), 2) as refunded_exchange_fee
    from {{ ref('refunded_invoices') }} as ri
        left join {{ ref('base_invoices') }} as i
            on ri.child_invoice_id = i.invoice_id
    where
        ri.child_invoice_exchange_fees > 0
        --for deposits, we don't give back the fx amounts to the client when we refund the deposit starting in 2023
        and (
            i.type not in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT')
            and i.issued_at >= '2023-01-01'
        )
        or i.issued_at < '2023-01-01'

    group by 1
),

spread as (
    select
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        tr.created_at,
        tr.profile_id,
        coalesce(tr.team_id, inv.team_id) as team_id,
        inv.organization_id,
        inv.paid_at,
        inv.payment_currency as currency,
        inv.exchange_fee,
        coalesce(ri.refunded_exchange_fee, 0) as refunded_exchange_fee,
        abs(tr.amount) as amount,
        coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8) as tr_rate,
        iff(tr.currency not like 'USD%' and tr_rate = 1, c.fx_rate_from_forex, tr_rate) as fx_rate,
        c.fx_rate_from_forex,
        inv.currency_rates['risks'][inv.payment_currency]::numeric(38, 8) as fx_risks,
        inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
        case
            when inv.created_at < '2020-09-09' and coalesce(inv.exchange_fee, 0) = 0 and inv.currency != inv.payment_currency then 'v1'
            when inv.created_at >= '2020-08-17' and inv.exchange_fee > 0 then 'v2'
        end as version
    from
        {{ ref('int_transactions') }} as tr
        inner join {{ ref('stg_deel_public__invoice') }} as inv
            on tr.transaction_id = inv.transaction_id
        left join conversion as c
            on
                tr.currency = c.to_currency
                and inv.paid_at::date = c.conversion_date
        left join refunded_input as ri on inv.invoice_id = ri.root_invoice_id
    where
        (
            inv.is_paid = true
            or (
                inv.status = 'processing'
                and inv.paid_at is not null
            )
            or (inv.processed_at is not null)
        )
        and inv.root_invoice_id is null
),

final as (
    select
        transaction_id,
        invoice_id,
        invoice_oid,
        created_at,
        profile_id,
        team_id,
        organization_id,
        paid_at,
        currency,
        exchange_fee,
        refunded_exchange_fee,
        fx_rate_from_forex,
        fx_rate,
        fx_risks,
        fx_risk,
        version,
        case version
            when 'v1' then amount * coalesce(fx_risks, fx_risk, 0)
            when 'v2' then exchange_fee - refunded_exchange_fee
        end as rev_amount,
        rev_amount / fx_rate as amount_usd
    from spread
    where
        version is not null
        and (amount != 0 or exchange_fee != 0)
)

select *
from final
