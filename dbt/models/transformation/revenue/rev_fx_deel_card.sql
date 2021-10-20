{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- TODO move 0.01, 0.994, and 0.006 do a separate table with historical values, this will reduce the case complexity
-- 13 and 14
with base as(
    select 
        t.card_transaction_id as transaction_id,
        t.card_id,
        t.created_at,
        t.card_user_id as profile_id, 
        t.transaction_currency as currency,
        abs(t.account_amount)::float amount,

        case 
            when t.type in ('deposit', 'withdrawal') then round((abs(t.account_amount)::float / 0.994) * 0.006, 2)
            when t.type = 'pos_tx' then round(abs(t.account_amount)::float * 0.01, 2)
        end as amount_usd,
        case
            when t.type in ('deposit', 'withdrawal') then 'deel_card'
            when t.type = 'pos_tx' then 'expenditure' 
        end as revenue_type,

        t.dbt_valid_from as valid_from,
        {{ stop_date([{'t':true}]) }} as stop_date
    from 
        {{ ref('card_transactions_snapshot') }} t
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
    b.amount,
    b.amount_usd / ifNull(nullIf(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as amount_usd,
    b.revenue_type,
    {{ dbt_greatest(['b.valid_from', 'm.valid_from']) }} as valid_from,
    nullIf(least(ifNull(b.stop_date, current_timestamp()), ifNull(m.stop_date, current_timestamp())), current_timestamp()) as stop_date
from 
    base b
    left join {{ ref('base_team_card_mapping') }} m
        on b.card_id = m.card_id
        and b.valid_from < ifNull(m.stop_date, current_timestamp())
        and m.valid_from < ifNull(b.stop_date, current_timestamp())
where
    b.revenue_type is not null