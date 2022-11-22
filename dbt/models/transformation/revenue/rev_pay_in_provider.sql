{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["hourly", "revenue"]
) }}

-- noqa: disable=L014
with conversion as (
    select
        fxt.conversion_date::date as created_at_fx,
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as conv_rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
),

providers as (
    select 
        tr.transaction_id, 
        inv.invoice_id,
        inv.invoice_oid,
        tr.created_at, 
        tr.profile_id, 
        coalesce(tr.team_id, inv.team_id) as team_id,
        inv.paid_at,
        inv.payment_currency as currency,
        abs(tr.amount) as amount,
        ifnull(inv.currency_rates['rates'][tr.currency], 1)::numeric(38,8) as inv_rate, 
        iff(tr.currency not like 'USD%' and inv_rate = 1, c.conv_rate, inv_rate) as fx_rate,      
        try_cast(inv.payment_method_fees['fixed']::text as numeric(38,8)) as providerFixed,
        try_cast(inv.payment_method_fees['variable']::text as numeric(38,8)) as providerVariable
    from 
        {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
        join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv 
            on inv.transaction_id = tr.transaction_id
        left join conversion c
            on tr.currency = c.to_currency
            and inv.paid_at::date = c.created_at_fx
    where 
        inv.is_paid = true
        and inv.root_invoice_id is null
        and inv.payment_method_fees is not null
)

/**************************
'fixed' -- 18
'variable' -- 19
**************************/

{% set types = ['providerFixed', 'providerVariable'] %}

{% for type in types %}
    select
        transaction_id, 
        invoice_id,
        invoice_oid,
        created_at, 
        profile_id, 
        team_id,
        paid_at,
        providerFixed as provider_fixed,
        providerVariable as provider_variable,
        replace('{{ type }}', 'provider', '') as provider_type,
        {{ type }} as amount,
        currency,
        fx_rate,
        {{ type }} / fx_rate as amount_usd
    from providers
    where
        {{ type }} is not null

    {% if type != types[-1] %}
        union all
    {% endif %}

{% endfor %}