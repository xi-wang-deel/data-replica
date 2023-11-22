-- rev_fx_deel_card.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- TODO move 0.01, 0.994, and 0.006 do a separate table with historical values, this will reduce the case complexity
-- 13 and 14
with base as (
    select
        t.card_transaction_id as transaction_id,
        t.card_id,
        t.created_at,
        t.card_user_id as profile_id,
        t.transaction_currency as currency,
        -- abs(t.account_amount)::float as amount,
        case
            when t.type in ('deposit', 'withdrawal') then (abs(t.transaction_amount)::float / 0.994) * 0.006
            when t.type = 'pos_tx' then abs(t.transaction_amount)::float * 0.01
        end as amount,

        case
            when t.type in ('deposit', 'withdrawal') then (abs(t.account_amount)::float / 0.994) * 0.006
            when t.type = 'pos_tx' then abs(t.account_amount)::float * 0.01
        end as amount_usd,
        case
            when t.type in ('deposit', 'withdrawal') then 'deel_card'
            when t.type = 'pos_tx' then 'expenditure'
        end as revenue_type
    from
        {{ ref('int_deel_card_transactions') }} as t
    where
        t.transaction_currency != 'USD'
        and t.status = 'approved'
)


/* Map to team_id */
-- Card transactions map to the team_ids, but as a card has multiple transactions
-- those transactions may belong to different team. 
-- This menas that a card_id can have multiple teams.
-- To account for it, the fee "amount" evenly distributed among those teams.

select
    b.transaction_id,
    b.created_at,
    b.profile_id,
    m.team_id,
    b.currency,
    b.amount / coalesce(nullif(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as amount,
    b.amount_usd / coalesce(nullif(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as amount_usd,
    b.revenue_type
from
    base as b
    left join {{ ref('base_team_card_mapping') }} as m
        on
            b.card_id = m.card_id
            and b.profile_id = m.contractor_profile_id
            and b.created_at::date = m.date
where
    b.revenue_type is not null
