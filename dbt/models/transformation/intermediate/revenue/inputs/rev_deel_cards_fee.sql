-- rev_deel_cards_fee

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with base as (
    select
        f.fee_id as transaction_id,
        f.created_at,
        f.currency,
        f.card_id,
        f.payment_date as paid_at,
        f.description as type,
        f.amount::float as amount_usd,
        u.contractor_id as profile_id
    from
        {{ ref('int_deel_card_fees') }} as f
        inner join {{ ref('int_deel_card_cards') }} as c
            on f.card_id = c.card_id
        inner join {{ ref('stg_deel_cards__users') }} as u
            on c.card_user_id = u.card_user_id
    where
        f.is_paid = true
        and f.description != 'Exchange Fee' -- TODO: Should this be a rev stream?
),


/* Map to team_id */
-- Card transactions map to the team_ids, but as a card has multiple transactions
-- those transactions may belong to different team. 
-- This menas that a card_id can have multiple teams.
-- To account for it, the fee "amount" evenly distributed among those teams.
final as (
    select
       {{ dbt_utils.generate_surrogate_key(['b.transaction_id', 'b.profile_id', 'm.team_id']) }} as unique_key,
        b.transaction_id,
        m.team_id,
        b.created_at,
        b.currency,
        b.card_id,
        b.paid_at,
        b.type,
        b.amount_usd / coalesce(nullif(count(distinct m.team_id) over (partition by m.card_id), 0), 1) as amount_usd,
        b.profile_id
    from
        base as b
        left join {{ ref('base_team_card_mapping') }} as m
            on
                b.card_id = m.card_id
                and b.profile_id = m.contractor_profile_id
                and b.created_at::date = m.date
)

select *
from final
