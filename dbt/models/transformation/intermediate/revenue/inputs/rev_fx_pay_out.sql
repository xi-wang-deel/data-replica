-- rev_fx_pay_out.sql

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

transactions as (
    select
        tr.transaction_id,
        tr.invoice_id,
        tr.invoice_oid,
        tr.team_id,
        tr.created_at,
        abs(tr.amount) as absolute_transaction_amount_local_currency,
        tr.currency,
        tr.profile_id,
        tr.contract_id
    from
        {{ ref('int_transactions') }} as tr
    where
        tr.transaction_type = 'pay_out'
),

withdrawal as (
    select
        withdrawal_id,
        transaction_id,
        paid_at,
        payment_method,
        rates,
        created_at
    from {{ ref('stg_deel_public__withdrawal') }}
    where
        status = 'paid'
        and paid_at is not null
),

payments as (
    select
        transaction_id,
        fees_fx_spread as fx_spread,
        fees_exchange_fixed as exchange_fixed,
        fees_exchange_variable as exchange_variable,
        fees_provider_fixed as provider_fixed,
        fees_provider_variable as provider_variable,
        fees_provider_cross_border as provider_crossborder
    from {{ ref('int_payments_payment') }}
    where
        is_treasury_transfer_payment = false
        and is_payment_request_part_payment = false
),

org_map as (
    select
        date,
        contractor_profile_id,
        contract_id,
        organization_id,
        count(*) over (partition by contractor_profile_id, date) as org_count
    from {{ ref('temp_contract_profile_org_mapping') }}
    group by 1, 2, 3, 4
),

joins_payout as (
    select
        tr.transaction_id,
        tr.invoice_id,
        w.paid_at::date as paid_date,
        w.paid_at as paid_at,
        w.payment_method,
        om.contract_id,
        om.organization_id,
        tr.currency,
        tr.profile_id,
        coalesce(w.rates['rates'][tr.currency], 1)::numeric(38, 8) as tr_rate,
        c.fx_rate_from_forex,
        iff(tr.currency not like 'USD%' and tr_rate = 1, c.fx_rate_from_forex, tr_rate) as fx_rate,
        div0null(p.fx_spread, coalesce(om.org_count, 1)) as payout_fx_spread,
        div0null(p.exchange_fixed, coalesce(om.org_count, 1)) as payout_provider_fx_fixed,
        div0null(p.exchange_variable, coalesce(om.org_count, 1)) as payout_provider_fx_variable,
        div0null(p.provider_fixed, coalesce(om.org_count, 1)) as payout_provider_fixed,
        div0null(p.provider_variable, coalesce(om.org_count, 1)) as payout_provider_variable,
        div0null(p.provider_crossborder, coalesce(om.org_count, 1)) as payout_provider_cross_border
    from
        transactions as tr
        inner join withdrawal as w
            on tr.transaction_id = w.transaction_id
        inner join payments as p
            on tr.transaction_id = try_to_number(p.transaction_id)
        left join conversion as c
            on
                tr.currency = c.to_currency
                and w.paid_at::date = c.conversion_date
        left join org_map as om
            on
                w.paid_at::date = om.date::date
                and tr.profile_id = om.contractor_profile_id

    union all

    select
        tr.transaction_id,
        tr.invoice_id,
        w.created_at::date as paid_date,
        w.created_at as paid_at,
        w.payment_method,
        om.contract_id,
        om.organization_id,
        wd.provider_fee_currency as currency,
        tr.profile_id,
        coalesce(w.rates['rates'][wd.provider_fee_currency], 1)::numeric(38, 8) as tr_rate,
        c.fx_rate_from_forex,
        iff(wd.provider_fee_currency not like 'USD%' and tr_rate = 1, c.fx_rate_from_forex, tr_rate) as fx_rate,
        div0null(wd.exchange_fee, coalesce(om.org_count, 1)) as payout_fx_spread,
        0 as payout_provider_fx_fixed,
        div0null(wd.provider_fee, coalesce(om.org_count, 1)) as payout_provider_fx_variable,
        0 as payout_provider_fixed,
        0 as payout_provider_variable,
        0 as payout_provider_cross_border

    from
        {{ ref('stg_deel_client_payments__client_withdrawal_details') }} as wd
        inner join withdrawal as w
            on wd.withdrawal_id = w.withdrawal_id
        left join conversion as c
            on
                wd.provider_fee_currency = c.to_currency
                and wd.created_at::date = c.conversion_date
        inner join transactions as tr
            on w.transaction_id = tr.transaction_id
        left join org_map as om
            on
                w.paid_at::date = om.date::date
                and tr.profile_id = om.contractor_profile_id
    where wd.withdrawal_type = 'CLIENT_BALANCE_WITHDRAWAL'
),

union_payout as (
    {% set types = ['payout_fx_spread',
    'payout_provider_fx_fixed',
    'payout_provider_fx_variable',
    'payout_provider_fixed',
    'payout_provider_variable',
    'payout_provider_cross_border'] %}

    {% for type in types %}
        select
            p.transaction_id,
            p.invoice_id,
            p.contract_id,
            p.organization_id,
            p.profile_id,
            s.revenue_stream_id,
            p.currency,
            p.payment_method,
            p.fx_rate,
            {{ type }} as amount_in_local_currency,
            {{ type }} / p.fx_rate as revenue_in_usd,
            p.paid_date as revenue_date,
            p.paid_at as revenue_date_ts,
            p.paid_date as sales_revenue_date

        from joins_payout as p
            left join {{ ref('stg_deel_revenue__revenue_streams') }} as s
                on s.revenue_stream_code = '{{ type }}'
        where
            {{ type }} != 0

        {% if not loop.last -%} union all {%- endif %}
    {% endfor %}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transaction_id', 'invoice_id', 'contract_id', 'revenue_stream_id']) }} as unique_key,
        null as line_item_id,
        transaction_id,
        invoice_id,
        contract_id,
        organization_id,
        revenue_stream_id,
        profile_id,

        -- Strings
        currency,
        null as line_item_type,
        null as invoice_status,
        payment_method,

        -- Numbers
        fx_rate,
        amount_in_local_currency,
        revenue_in_usd,

        -- Timestamps
        revenue_date,
        revenue_date_ts,
        sales_revenue_date

    from union_payout
)

select * from final
