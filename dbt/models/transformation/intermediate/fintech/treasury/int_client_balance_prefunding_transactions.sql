-- int_client_balance_prefunding_transactions

{{
  config(
    materialized = 'table',
    unique_key = 'client_balance_transaction_id',
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with orgs_with_prefunding as ( --selecting the first one off funding transaction for each organization | currency
    select
        organization_id,
        currency,
        min(created_at) as first_prefunding_at
    from {{ ref('int_client_balance_transactions') }}
    where
        type = 'ONE_OFF_FUNDING'
        and cancelled_at is null
    group by all
),

sorted_transactions as ( -- base query with all prefunding (one_off_funding) and outgoing transactions
    select
        c.client_balance_transaction_id,
        c.organization_id,
        c.created_at,
        c.type,
        c.currency,
        c.amount,
        c.amount_usd,
        row_number() over (partition by c.organization_id, c.currency order by c.created_at) as rn
    from
        {{ ref('int_client_balance_transactions') }} as c
        left join orgs_with_prefunding as o
            on
                c.organization_id = o.organization_id
                and c.currency = o.currency
    where
        true
        and c.created_at >= o.first_prefunding_at
        and c.cancelled_at is null
        and c.type not in ('EOR_FUNDING_PAY_IN', 'EOR_FUNDING_PAY_OUT') -- EOR funding transactions are computed separately from the client balanace
        and (c.type in ('ONE_OFF_FUNDING') or c.amount < 0)  -- considering all ONE OFF FUNDING or negative transactions
),

recursive_sum as (
    -- recursive SQL join
    /*
    the goal of the model is to calculate how much money it's possible to earn in notional pool from pre-funding transactions
    There's not a separate balance for normal transactions and pre-funding transactions
    This model is calculating an approximate balance of pre-funding transactions considering a conservative approach.
    where it will sum all pre-funding transactions and subtract all negative transactions (except EOR Funding)
    The balance will be zero if bellow zero, as it's not expected that a client will have a negative balance.
    */
    select
        client_balance_transaction_id,
        organization_id,
        created_at,
        type,
        currency,
        amount,
        amount as balance_lc,
        case
            when amount < 0 then 0 -- if first transaction is negative, balance is 0
            else amount
        end as balance_ajusted_lc,
        amount_usd,
        amount_usd as balance_usd,
        case
            when amount_usd < 0 then 0 -- if first transaction is negative, balance is 0
            else amount_usd
        end as balance_ajusted_usd,
        rn
    from
        sorted_transactions
    where
        rn = 1

    union all

    select
        t.client_balance_transaction_id,
        t.organization_id,
        t.created_at,
        t.type,
        t.currency,
        t.amount,
        r.balance_lc + t.amount as balance_lc, -- normal running balance
        case
            when r.balance_lc + t.amount < 0 then 0 -- if running balance is negative, replace it with 0.
            else r.balance_lc + t.amount
        end as balance_ajusted_lc,
        t.amount_usd,
        r.balance_usd + t.amount_usd as balance_usd, -- normal running balance
        case
            when r.balance_usd + t.amount_usd < 0 then 0 -- if running balance is negative, replace it with 0.
            else r.balance_usd + t.amount_usd
        end as balance_ajusted_usd,
        t.rn
    from sorted_transactions as t
        inner join recursive_sum as r
            on
                t.organization_id = r.organization_id
                and t.currency = r.currency
                and t.rn = r.rn + 1 --join with next transaction
),

final as (
    select
        -- IDs
        client_balance_transaction_id,
        organization_id,
        -- Strings
        type,
        currency,
        -- Numerics
        amount,
        balance_ajusted_lc as balance_lc,
        amount_usd,
        balance_ajusted_lc * amount_usd / amount as balance_usd,
        -- Booleans
        created_at
        = max(created_at) over (partition by organization_id, currency, date_trunc(day, created_at) order by created_at desc) as is_eod_balance,
        -- Dates
        -- Timestamps
        created_at
        -- Semi-structured data
    from recursive_sum
)

select *
from final
