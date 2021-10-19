{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

with base as(
    select 
        f.fee_id as transaction_id, 
        f.created_at, 
        f.currency, 
        f.card_id, 
        f.payment_date as paid_at, 
        f.description as type,
        f.amount::float as amount_usd, 
        u.contractor_id as profile_id,
        greatest(f.dbt_valid_from, c.dbt_valid_from, u.dbt_valid_from) as valid_from,
        {{ stop_date([{'f':true}, {'c':true}, {'u':true}]) }} as stop_date
    from 
        {{ ref('card_fees_snapshot') }} f
        join {{ ref('cards_snapshot') }} c 
            on c.card_id = f.card_id
            and {{ join_snapshots('f', 'c') }}  
        join {{ ref('card_user_snapshot') }} u 
            on u.card_user_id = c.card_user_id
            and {{ join_snapshots('u', 'c') }}
    where 
        f.is_paid = true
        and f.description != 'Exchange Fee' -- TODO: Should this be a rev stream?
)


/* Map to team_id */
-- Card transactions map to the team_ids, but as a card has multiple transactions
-- those transactions may belong to different team. 
-- This menas that a card_id can have multiple teams.
-- To account for it, the fee "amount" evenly distributed among those teams.

select 
    b.transaction_id, 
    m.team_id,
    b.created_at, 
    b.currency, 
    b.card_id, 
    b.paid_at, 
    b.type,
    b.amount_usd / ifNull(nullIf(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as amount_usd,
    b.profile_id,
    {{ dbt_greatest(['b.valid_from', 'm.valid_from']) }} as valid_from,
    nullIf(least(ifNull(b.stop_date, current_timestamp()), ifNull(m.stop_date, current_timestamp())), current_timestamp()) as stop_date
from 
    base b
    left join {{ ref('base_team_card_mapping') }} m
        on b.card_id = m.card_id
        and b.valid_from < ifNull(m.stop_date, current_timestamp())
        and m.valid_from < ifNull(b.stop_date, current_timestamp())
