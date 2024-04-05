-- rev_pay_in_provider.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- noqa: disable=L014
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

providers as (
    select
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        tr.created_at,
        tr.profile_id,
        coalesce(tr.team_id, inv.team_id) as team_id,
        inv.organization_id,
        inv.paid_at,
        inv.status,
        inv.payment_currency as currency,
        abs(tr.amount) as amount,
        coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8) as inv_rate,
        c.fx_rate_from_forex,
        iff(tr.currency not like 'USD%' and inv_rate = 1, c.fx_rate_from_forex, inv_rate) as fx_rate,
        try_cast(inv.payment_method_fees['fixed']::text as numeric(38, 8)) as providerFixed,
        try_cast(inv.payment_method_fees['variable']::text as numeric(38, 8)) as providerVariable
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
        organization_id,
        paid_at,
        status,
        providerFixed as provider_fixed,
        providerVariable as provider_variable,
        replace('{{ type }}', 'provider', '') as provider_type,
        {{ type }} as amount,
        currency,
        fx_rate_from_forex,
        fx_rate,
        {{ type }} / fx_rate as amount_usd
    from providers
    where
        {{ type }} != 0

    {% if type != types[-1] %}
        union all
    {% endif %}

{% endfor %}
