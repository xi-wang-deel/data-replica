-- int_transactions

{{
  config(
    materialized = 'incremental',
    unique_key = 'transaction_id',
    incremental_strategy = 'merge',
    transient = false,
    schema = 'fintech',
    tags = ['hourly','weekly_full_refresh']
  )
}}

{%- if execute and is_incremental() -%} 
    {%- set date_query -%} -- noqa
        select max(_fivetran_synced)::date - interval '2 days' from {{ this }} -- noqa
    {% endset %}
    {%- set date_result = run_query(date_query) -%} 
    {%- set max_date = date_result.columns[0].values()[0] -%} -- noqa
{% endif %} -- noqa

with transactions as (
    select
        t.transaction_id,
        t.profile_id,
        t.contract_id,
        t.advance_id,
        try_to_number(t.item_id) as item_id,
        t.deel_card_tx_id,
        t.repayment_id,
        t.transaction_type,
        t.currency,
        t.amount,
        t.pending,
        t.completed_at,
        t.created_at,
        t.updated_at,
        t.deleted_at,
        t._fivetran_synced
    from {{ ref('stg_deel_public__transactions') }} as t
    where
        t.deleted_at is null

    {% if is_incremental() %}
            and t._fivetran_synced::date >= '{{ max_date }}' -- noqa
    {% endif %}
),

invoices as (
    select
        i.invoice_id,
        i.invoice_oid,
        i.team_id,
        i.contract_id,
        i.currency_rates,
        i.payment_method,
        i._fivetran_synced
    from {{ ref('stg_deel_public__invoice') }} as i

    {% if is_incremental() %}
        where i._fivetran_synced::date >= '{{ max_date }}' -- noqa
    {% endif %}
),

contracts as (
    select
        c.contract_id,
        c.team_id,
        c.country,
        c._fivetran_synced
    from {{ ref('stg_deel_public__contract') }} as c

    {% if is_incremental() %}
        where c._fivetran_synced::date >= '{{ max_date }}' -- noqa
    {% endif %}
),

conversion as (
    select
        fx.conversion_date,
        fx.from_currency,
        fx.to_currency,
        fx.fx_rate
    from {{ ref('int_forex') }} as fx

    {% if is_incremental() %}
        where fx.conversion_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

withdrawals as (
    select w.*
    from {{ ref('stg_deel_public__withdrawal') }} as w

    {% if is_incremental() %}
        where w._fivetran_synced::date >= '{{ max_date }}' -- noqa
    {% endif %}
),

team as (
    select te.*
    from {{ ref('stg_deel_public__teams') }} as te

    {% if is_incremental() %}
        where te._fivetran_synced::date >= '{{ max_date }}' -- noqa
    {% endif %}
),

profile as (
    select p.*
    from {{ ref('stg_deel_public__profile') }} as p

    {% if is_incremental() %}
        where p._fivetran_synced::date >= '{{ max_date }}' -- noqa
    {% endif %}
),

withdraw_method as (
    select wm.*
    from {{ ref('stg_deel_public__withdraw_method') }} as wm

    {% if is_incremental() %}
        where wm._fivetran_synced::date >= '{{ max_date }}' -- noqa
    {% endif %}
),

joined_cte as (
    select
        t.transaction_id,
        t.profile_id,
        t.contract_id,
        i.invoice_id,
        i.invoice_oid,
        coalesce(i.team_id, c.team_id, c2.team_id) as team_id,
        c.country as transaction_country,
        wi.country as withdrawal_country,
        p.country as profile_country,
        coalesce(i.payment_method, wi.used_psp, wm.payment_method) as used_psp,
        t.advance_id,
        t.item_id,
        t.deel_card_tx_id,
        t.repayment_id,
        t.transaction_type,
        t.currency,
        t.amount,
        iff(t.currency in (
            'USD', 'USDC'), 1, coalesce(
            i.currency_rates['rates'][t.currency],
            wi.rates['rates'][t.currency], fx.fx_rate
        )::numeric(38, 8
        )) as currency_fx_rate, -- apply conversion directly here
        t.pending,
        t.completed_at,
        t.created_at,
        t.updated_at,
        t.deleted_at,
        t._fivetran_synced as t_fivetran_synced,
        c._fivetran_synced as c_fivetran_synced,
        i._fivetran_synced as i_fivetran_synced,
        wi._fivetran_synced as wi_fivetran_synced,
        wm._fivetran_synced as wm_fivetran_synced,
        p._fivetran_synced as p_fivetran_synced
    from
        transactions as t
        left join invoices as i
            on t.item_id = i.invoice_id
        left join contracts as c
            on i.contract_id = c.contract_id
        left join contracts as c2
            on t.contract_id = c2.contract_id
        left join conversion as fx
            on
                t.currency = fx.to_currency
                and t.created_at::date = fx.conversion_date
        left join withdrawals as wi
            on t.transaction_id = wi.transaction_id
        left join withdraw_method as wm
            on wi.transaction_id = wm.withdraw_method_id
        left join profile as p
            on t.profile_id = p.profile_id

),

final as (
    select
        -- IDs
        t.transaction_id,
        t.profile_id,
        t.contract_id,
        t.invoice_id,
        t.invoice_oid,
        t.team_id,
        t.advance_id,
        t.item_id,
        t.deel_card_tx_id,
        t.repayment_id,

        -- Strings
        t.transaction_type,
        t.currency,
        coalesce(t.transaction_country, t.withdrawal_country, bt.country, t.profile_country, 'Unknown') as transaction_country,
        t.used_psp,
        -- Numerics
        t.amount,
        t.currency_fx_rate, -- apply conversion directly here
        abs(t.amount) / t.currency_fx_rate as amount_usd,
        -- Booleans
        t.pending,

        -- Dates

        -- Timestamps
        t.completed_at,
        t.created_at,
        t.updated_at,
        t.deleted_at,
        greatest_ignore_nulls(
            t.t_fivetran_synced,
            t.c_fivetran_synced,
            t.i_fivetran_synced,
            t.wi_fivetran_synced,
            t.wm_fivetran_synced,
            t.p_fivetran_synced,
            bt._fivetran_synced
        )::date as _fivetran_synced

        -- Semi-structured data
    from joined_cte as t
        left join team as bt
            on t.team_id = bt.team_id

)

select *
from final
