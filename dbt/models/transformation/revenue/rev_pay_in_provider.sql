{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}


with providers as(
    select 
        tr.transaction_id, 
        inv.invoice_id,
        tr.created_at, 
        tr.profile_id, 
        tr.team_id,
        inv.paid_at,
        inv.payment_currency as currency,
        abs(tr.amount) as amount,
        coalesce(inv.currency_rates['rates'][inv.payment_currency],1)::numeric(38,8) as fx_rate,
        inv.payment_method_fees['fixed']::numeric(38,8) as providerFixed,
        inv.payment_method_fees['variable']::numeric(38,8) providerVariable,
        greatest(tr.dbt_valid_from, inv.dbt_valid_from) as valid_from,
        {{ stop_date([{'tr':true}, {'inv':true}]) }} as stop_date
    from 
        {{ ref('transactions_snapshot') }} tr
        join {{ ref('invoices_snapshot') }} inv 
            on inv.transaction_id = tr.transaction_id
            and {{ join_snapshots('inv', 'tr') }}
    where 
        inv.status = 'paid'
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
        created_at, 
        profile_id, 
        team_id,
        paid_at,
        currency,
        amount,
        fx_rate,
        providerFixed,
        providerVariable,
        replace('{{ type }}', 'provider', '') as provider_type,
        round({{ type }} / fx_rate ,2) as amount_usd,
        valid_from,
        stop_date
    from providers
    where
        {{ type }} is not null

    {% if type != types[-1] %}
        union all
    {% endif %}

{% endfor %}