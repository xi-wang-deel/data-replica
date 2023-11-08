-- rev_deel_cards_interchange.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}


with refunds as (
    select
        original_card_transaction_id,
        transaction_currency,
        listagg(card_transaction_id, ', ') as refunded_card_transaction_ids,
        sum(transaction_amount) as transaction_amount,
        sum(transaction_amount_usd) as transaction_amount_usd
    from
        {{ ref('rev_refunded_card_transactions') }}
    group by
        1, 2
),

transactions as (
    select
        t.card_transaction_id,
        r.refunded_card_transaction_ids,
        c.card_user_id as profile_id,
        t.card_id,
        t.created_at,

        case
            when r.refunded_card_transaction_ids is not null and r.transaction_currency = t.transaction_currency
                then t.transaction_amount - r.transaction_amount     -- These are converted to USD later on
            when r.refunded_card_transaction_ids is not null and r.transaction_currency != t.transaction_currency
                then t.account_amount - r.transaction_amount_usd
            when r.refunded_card_transaction_ids is null then t.account_amount
        end as transaction_amount,

        iff(
            r.refunded_card_transaction_ids is not null and r.transaction_currency = t.transaction_currency,
            t.transaction_currency, t.account_currency  -- account_currency is always USD
        ) as transaction_currency,

        t.transaction_currency as original_transaction_currency,
        t.transaction_amount as original_transaction_amount,

        r.transaction_amount_usd * -1 as refunded_amount_usd,
        r.transaction_amount * -1 as refunded_amount,
        r.transaction_currency as refunded_currency,
        t.dbt_valid_from as valid_from
    from
        {{ date_snapshot('card_transactions_snapshot', 'card_transaction_id') }} as t
        inner join {{ ref('int_deel_card_cards') }} as c
            on t.card_id = c.card_id
        left join refunds as r
            on t.card_transaction_id = r.original_card_transaction_id
    where
        t.type = 'pos_tx'
        and t.status = 'approved'
),

-- Only get the needed conversion rates, need the latest per currency to avoid possible missing values
conversion_dates as (
    select
        t.card_transaction_id,
        (
            select max(forex.conversion_date) as mx
            from {{ ref('int_forex') }} as forex
            where forex.conversion_date <= t.created_at and forex.to_currency = t.transaction_currency
        )
            as conversion_date
    from transactions as t
    where
        t.transaction_currency != 'USD'
        and t.transaction_amount > 0
),

base as (
    select
        t.card_transaction_id,
        t.profile_id,
        t.card_id,
        t.created_at,
        t.original_transaction_amount,
        t.original_transaction_currency,
        t.transaction_amount,
        fx.fx_rate as fx_rate,
        iff(
            t.refunded_card_transaction_ids is not null and t.transaction_currency != 'USD' and t.transaction_amount > 0,
            t.transaction_amount / fx.fx_rate, t.transaction_amount
        ) as transaction_amount_usd,
        t.transaction_currency,
        t.refunded_amount_usd,
        t.refunded_amount,
        t.refunded_currency,
        t.valid_from
    from
        transactions as t
        left join conversion_dates as d
            on t.card_transaction_id = d.card_transaction_id
        left join {{ ref('int_forex') }} as fx
            on
                d.conversion_date = fx.conversion_date
                and t.transaction_currency = fx.to_currency
    where
        t.transaction_amount != 0
),


/* Map to team_id */
-- Card transactions map to the team_ids, but as a card has multiple transactions
-- those transactions may belong to different team. 
-- This menas that a card_id can have multiple teams.
-- To account for it, the fee "amount" evenly distributed among those teams.

final as (
    select
        b.card_transaction_id as transaction_id,
        b.profile_id,
        b.card_id,
        m.team_id,
        b.created_at,
        b.transaction_amount_usd as total_transaction_amount_usd,
        b.original_transaction_amount as total_transaction_amount,
        b.transaction_currency as currency,
        b.fx_rate,

        b.refunded_amount_usd,
        b.refunded_amount,
        b.refunded_currency,

        b.transaction_amount_usd * iff(b.transaction_amount_usd < 50, 0.0025, 0.0050) as total_interchange_usd,
        (b.transaction_amount_usd * iff(b.transaction_amount_usd < 50, 0.0025, 0.0050))
        / coalesce(nullif(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as amount_usd,

        (b.transaction_amount * iff(b.transaction_amount_usd < 50, 0.0025, 0.0050))
        / coalesce(nullif(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as amount,  -- local currency amount

        b.original_transaction_amount
        / coalesce(nullif(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as original_transaction_amount_by_teams,
        b.transaction_amount_usd / coalesce(nullif(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as transaction_amount_usd_by_teams
    from
        base as b
        left join {{ ref('base_team_card_mapping') }} as m
            on
                b.card_id = m.card_id
                and b.created_at = m.date
)

select *
from final
