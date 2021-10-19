{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}


with conversion as (
    select 
        fxt.created_at::date as created_at_fx, 
        fxt.from_currency, 
        fxt.to_currency, 
        max(fxt.rate) as rate
    from 
        {{ ref('forex') }} fxt
    where 
        fxt.to_currency in ('SGD')
        and fxt.from_currency in ('USD')
    group by 1,2,3
),

base as (
    select  
        c.card_transaction_id as transaction_id, 
        cr.card_user_id as profile_id,  
        cr.card_id,
        c.created_at, 
        c.interchange_fee::float as amount_sgd, 
        c.currency, 
        c.settlement_currency,
        object_construct('refNumber', c.reference, 'authCode', c.data['authorization_code'], 'cardHashId', c.card_id, 'clientHashId', c.client_id) as payload,
        fxt.rate,
        fxt.created_at_fx, 
        fxt.to_currency,
        round(c.interchange_fee::float / fxt.rate, 2) as amount_usd,
        {{ dbt_greatest(['c.dbt_valid_from', 'cr.dbt_valid_from']) }} as valid_from,
        {{ stop_date([{'c':false}, {'cr':true}]) }} as stop_date
    from
        {{ ref('credit_card_snapshot') }} c  -- payments
        left join {{ ref('cards_snapshot') }} cr 
            on cr.external_card_id = c.card_id
            and {{ join_snapshots('c', 'cr') }} 
        left join conversion fxt
            on c.settlement_currency = fxt.to_currency 
            and c.created_at = fxt.created_at_fx
    where 
        lower(c.status) = 'success'
)


/* Map to team_id */
-- Card transactions map to the team_ids, but as a card has multiple transactions
-- those transactions may belong to different team. 
-- This menas that a card_id can have multiple teams.
-- To account for it, the fee "amount" evenly distributed among those teams.

select
    b.transaction_id, 
    b.profile_id,  
    b.card_id,
    m.team_id,
    b.created_at, 
    b.amount_sgd, 
    b.currency, 
    b.settlement_currency,
    b.payload,
    b.rate,
    b.created_at_fx, 
    b.to_currency,
    b.amount_usd / ifNull(nullIf(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as amount_usd, 
    {{ dbt_greatest(['b.valid_from', 'm.valid_from']) }} as valid_from,
    nullIf(least(ifNull(b.stop_date, current_timestamp()), ifNull(m.stop_date, current_timestamp())), current_timestamp()) as stop_date
from 
    base b
    left join {{ ref('base_team_card_mapping') }} m
        on b.card_id = m.card_id
        and b.valid_from < ifNull(m.stop_date, current_timestamp())
        and m.valid_from < ifNull(b.stop_date, current_timestamp())
