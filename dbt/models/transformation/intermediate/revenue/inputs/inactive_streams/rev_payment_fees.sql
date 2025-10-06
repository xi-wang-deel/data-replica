-- rev_payment_fees

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['do_not_run']
) }}
-- do_not_run tag in order to stop refreshing the model (last revenue on April'22), but still using it in fact_revenues_base
-- 20
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

final as (
    select
        tr.transaction_id,
        tr.created_at,
        tr.profile_id,
        coalesce(tr.team_id, inv.team_id) as team_id,
        inv.organization_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.paid_at,
        inv.status,
        inv.payment_currency as currency,
        abs(inv.fee) as amount,
        coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8) as inv_rate,
        c.fx_rate_from_forex,
        iff(tr.currency not like 'USD%' and inv_rate = 1, c.fx_rate_from_forex, inv_rate) as fx_rate,
        abs(inv.fee) / fx_rate as amount_usd
    from
        {{ ref('int_transactions') }} as tr
        inner join {{ ref('stg_deel_public__invoice') }} as inv
            on tr.transaction_id = inv.transaction_id
        left join conversion as c
            on
                tr.currency = c.to_currency
                and inv.paid_at::date = c.conversion_date
    where
        (
            inv.is_paid = true
            or (
                inv.status = 'processing'
                and inv.paid_at is not null
            )
            or (inv.processed_at is not null)
        )
        and tr.transaction_type = 'pay_in'
        and tr.created_at between '2000-01-01' and '2021-04-22'
        and inv.root_invoice_id is null
        and inv.payment_method is not null
        and inv.fee != 0
)

select *
from final
