-- rev_fx_pay_out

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

payout as (
    select
        tr.transaction_id,
        tr.invoice_id,
        tr.invoice_oid,
        tr.team_id,
        tr.created_at,
        w.paid_at,
        w.payment_method,
        abs(tr.amount) as amount,
        tr.currency,
        tr.profile_id,
        coalesce(w.rates['rates'][tr.currency], 1)::numeric(38, 8) as tr_rate,
        c.fx_rate_from_forex,
        iff(tr.currency not like 'USD%' and tr_rate = 1, c.fx_rate_from_forex, tr_rate) as fx_rate,
        p.provider,
        p.fees_fx_spread as fx_spread,
        p.fees_exchange_fixed as exchange_fixed,
        p.fees_exchange_variable as exchange_variable,
        p.fees_provider_fixed as provider_fixed,
        p.fees_provider_variable as provider_variable,
        p.fees_provider_cross_border as provider_crossborder
    from
        {{ ref('int_transactions') }} as tr
        inner join {{ ref('stg_deel_public__withdrawal') }} as w
            on tr.transaction_id = w.transaction_id
        inner join {{ ref('int_payments_payment') }} as p
            on tr.transaction_id = try_to_number(p.transaction_id)
        left join conversion as c
            on
                tr.currency = c.to_currency
                and w.paid_at::date = c.conversion_date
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
'provider_crossborder' -- 77
**************************/

{% set types = ['fx_spread', 'exchange_fixed', 'exchange_variable', 'provider_fixed', 'provider_variable', 'provider_crossborder'] %}

{% for type in types %}
    select
        transaction_id,
        invoice_id,
        invoice_oid,
        team_id,
        '{{ type }}' as payment_type,
        payment_method,
        created_at,
        paid_at,
        currency,
        profile_id,
        {{ type }} as amount,
        fx_rate_from_forex,
        fx_rate,
        provider,
        {{ type }} / fx_rate as amount_usd,
        {{ dbt_utils.generate_surrogate_key(['transaction_id', 'invoice_id', 'payment_type']) }} as unique_key
    from payout
    where
        {{ type }} != 0

    {% if type != types[-1] %}
        union all
    {% endif %}

{% endfor %}
