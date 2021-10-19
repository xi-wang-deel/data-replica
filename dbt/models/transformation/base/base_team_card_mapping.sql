{{ config(
    materialized = "view",
    schema = "base",
    tags = ["revenue"]
) }}


with contractor_team as (
    select
        contractor_profile_id,
        team_id,
        max(completed_at) as completed_at
    from
        {{ active_snapshot('contract_snapshot') }}
    where
        client_signed_at is not null    -- active contracts
        and contractor_signed_at is not null
    group by 1, 2
),

mappings as (
    select distinct
        ct.card_id,
        c.team_id,
        sum(ct.transaction_amount) over (partition by card_id, team_id order by card_id, team_id) as total_transaction_amount,
        ct.dbt_valid_from as valid_from,
        {{ stop_date([{'ct':true}]) }} as stop_date
    from
        {{ ref('card_transactions_snapshot') }} ct
        join contractor_team c
            on ct.contractor_id = c.contractor_profile_id
    --         and c.completed_at >= ct.created_at -- this skews aggregating transaction_amount
)

-- remove snasphot join dups
select
    card_id,
    team_id,
    total_transaction_amount,
    min(valid_from) as valid_from,
    null as stop_date
from mappings
where stop_date is null
group by 1, 2, 3

union all
select
    card_id,
    team_id,
    total_transaction_amount,
    valid_from,
    stop_date
from mappings
where stop_date is not null