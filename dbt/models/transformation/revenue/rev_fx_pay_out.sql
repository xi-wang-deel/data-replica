{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["hourly", "revenue"]
) }}


with conversion as (
    select
        fxt.conversion_date::date as created_at_fx,
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as conv_rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
),

payout as (
    select 
        tr.transaction_id,
        tr.invoice_id,
        tr.invoice_oid,
        tr.team_id,
        tr.created_at,
        w.paid_at, 
        abs(tr.amount) as amount, 
        tr.currency, 
        tr.profile_id,
        coalesce(w.rates['rates'][tr.currency], 1)::numeric(38,8) as tr_rate,
        iff(tr.currency not like 'USD%' and tr_rate = 1, c.conv_rate, tr_rate) as fx_rate,
        p.fees['fxSpread']::numeric(38, 8) as fx_spread,
        p.fees['exchangeFixed']::numeric(38, 8) as exchange_fixed,
        p.fees['exchangeVariable']::numeric(38, 8) as exchange_variable,
        p.fees['providerFixed']::numeric(38, 8) as provider_fixed,
        p.fees['providerVariable']::numeric(38, 8) as provider_variable
    from 
        {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
        join {{ date_snapshot('withdrawal_snapshot', 'withdrawal_id') }} w 
            on w.transaction_id = tr.transaction_id
        join {{ date_snapshot('payment_snapshot', 'payment_id') }} p 
            on tr.transaction_id = try_to_number(p.client_ref)
        left join conversion c
            on tr.currency = c.to_currency
            and w.paid_at::date = c.created_at_fx
    where 
        tr.transaction_type = 'pay_out'
        and w.status = 'paid'
        and w.paid_at is not null
)

/**************************
'fx_spread' -- 17
'exchange_fixed' -- 23
'exchange_variable' -- 24
'provider_fixed' -- 25
'provider_variable' -- 26
**************************/

{% set types = ['fx_spread', 'exchange_fixed', 'exchange_variable', 'provider_fixed', 'provider_variable'] %}

{% for type in types %}
    select
        transaction_id,
        invoice_id,
        invoice_oid,
        team_id,
        '{{ type }}' as payment_type,
        created_at, 
        paid_at, 
        currency, 
        profile_id,
        {{ type }} as amount,
        fx_rate,
        {{ type }} / fx_rate as amount_usd
    from payout
    where
        {{ type }} is not null

    {% if type != types[-1] %}
        union all
    {% endif %}

{% endfor %}