-- int_transactions

{{
  config(
    materialized = 'incremental',
    unique_key = 'transaction_id',
    incremental_strategy = 'merge',
    transient = false,
    schema = 'fintech',
    tags = ['hourly','invoice_full_refresh']
  )
}}

with transactions as (
    select
        transaction_id,
        profile_id,
        contract_id,
        advance_id,
        item_id,
        deel_card_tx_id,
        repayment_id,

        transaction_type,
        currency,

        amount,

        pending,

        completed_at,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced
    from {{ ref('stg_deel_public__transactions') }}
    where
        deleted_at is null
    {% if is_incremental() %}
        and _fivetran_synced >= (select max(_fivetran_synced)::date from {{ this }})
    {% endif %}
),

invoices as (
    select
        invoice_id,
        invoice_oid,
        team_id,
        contract_id,
        currency_rates,
        payment_method,
        _fivetran_synced
    from {{ ref('stg_deel_public__invoice') }}
),

contracts as (
    select
        contract_id,
        team_id,
        country,
        _fivetran_synced
    from {{ ref('stg_deel_public__contract') }}
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

withdrawals as (
    select
        transaction_id,
        country,
        used_psp,
        rates,
        _fivetran_synced
    from {{ ref('stg_deel_public__withdrawal') }}
),

team as (
    select
        team_id,
        country
    from {{ ref('base_team') }}
),

profile as (
    select
        profile_id,
        country,
        _fivetran_synced
    from {{ ref('stg_deel_public__profile') }}
),

withdraw_method as (
    select
        payment_method_id,
        payment_method,
        _fivetran_synced
    from {{ ref('stg_deel_payments__method') }}
    where
        archived_at is null
        and status = 'APPROVED'
),

repayments as (
    select
        repayment_id,
        currency_rates,
        exchange_fees
    from {{ ref('stg_deel_public__repayments') }}
),

joined_cte as (
    select
        t.transaction_id,
        t.profile_id,
        t.contract_id,
        i.invoice_id,
        i.invoice_oid,
        coalesce(i.team_id, c.team_id, c2.team_id) as team_id,
        coalesce(c.country, wi.country, bt.country, p.country, 'Unknown') as transaction_country,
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
        iff(t.repayment_id is not null, get_path(
            r.currency_rates, 'rates.' || t.currency)::float, iff(
            t.currency in ('USD', 'USDC'), 1,
            coalesce(i.currency_rates['rates'][t.currency], wi.rates['rates'][t.currency], fx.fx_rate)::float
        )) as currency_fx_rate,
        abs(t.amount) / currency_fx_rate as amount_usd,
        t.pending,
        t.completed_at,
        t.created_at,
        t.updated_at,
        t.deleted_at,
        greatest_ignore_nulls(
            t._fivetran_synced, c._fivetran_synced, i._fivetran_synced, wi._fivetran_synced, wm._fivetran_synced, p._fivetran_synced
        ) as _fivetran_synced
    from
        transactions as t
        left join invoices as i
            on
                try_to_number(t.item_id) = i.invoice_id
                and t.contract_id = i.contract_id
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
            on wi.transaction_id = wm.payment_method_id
        left join profile as p
            on t.profile_id = p.profile_id
        left join team as bt
            on coalesce(i.team_id, c.team_id, c2.team_id) = bt.team_id
        left join repayments as r
            on t.repayment_id = r.repayment_id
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
        t.transaction_country,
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
        t._fivetran_synced

        -- Semi-structured data
    from joined_cte as t

)

select *
from final
