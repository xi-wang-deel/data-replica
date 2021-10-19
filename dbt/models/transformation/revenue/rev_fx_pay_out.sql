{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}


with payout as(
    select 
        tr.transaction_id,
        tr.invoice_id,
        tr.team_id,
        tr.created_at,
        w.paid_at, 
        abs(tr.amount) as amount, 
        tr.currency, 
        tr.profile_id,
        coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) as fx_wrate,
        p.fees['fxSpread']::numeric(38,8) as fx_spread,
        p.fees['exchangeFixed']::numeric(38,8) exchange_fixed,
        p.fees['exchangeVariable']::numeric(38,8) exchange_variable,
        p.fees['providerFixed']::numeric(38,8) provider_fixed,
        p.fees['providerVariable']::numeric(38,8) provider_variable,
        greatest(tr.dbt_valid_from, w.dbt_valid_from, p.dbt_valid_from) as valid_from,
        {{ stop_date([{'tr':true}, {'w':false}, {'p':true}]) }} as stop_date
    from 
        {{ ref('transactions_snapshot') }} tr
        join {{ ref('withdrawal_snapshot') }} w 
            on w.transaction_id = tr.transaction_id
            and {{ join_snapshots('tr', 'w') }}
        join {{ ref('payment_snapshot') }} p 
            on tr.transaction_id = try_to_number(p.client_ref)
            and {{ join_snapshots('tr', 'p') }}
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
        team_id,
        '{{ type }}' as payment_type,
        created_at, 
        paid_at, 
        amount, 
        currency, 
        profile_id,
        round({{ type }} / fx_wrate, 2) as amount_usd,
        valid_from,
        stop_date
    from payout
    where
        {{ type }} is not null

    {% if type != types[-1] %}
        union all
    {% endif %}

{% endfor %}