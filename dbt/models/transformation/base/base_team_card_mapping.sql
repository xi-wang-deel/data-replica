{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly", "revenue"]
  )
}}

with contractor_team as (
    select
        contractor_profile_id,
        team_id,
        created_at::date as start_date,
        dbt_valid_to::date as end_date
    from 
        {{ ref('contract_snapshot') }}
    where 
        team_id is not null
        and contractor_profile_id is not null
    qualify row_number() over (partition by contract_id order by dbt_valid_from) = 1

    union all
    select
        contractor_profile_id,
        team_id,
        dbt_valid_from::date as start_date,
        lag(dbt_valid_from::date) over (partition by contractor_profile_id, team_id order by dbt_valid_from desc) as end_date
    from
        {{ ref('contract_snapshot') }}
    where
        team_id is not null
        and contractor_profile_id is not null
        and client_signed_at is not null
        and contractor_signed_at is not null
    qualify row_number() over (partition by contractor_profile_id, dbt_valid_from::date order by dbt_valid_from desc) = 1
    order by 3
)

select distinct
    d.date,
    cc.card_id,
    c.contractor_profile_id,
    c.team_id
from
    contractor_team c
    join {{ ref('dim_date') }} d
        on c.start_date <= d.date
        and ifnull(c.end_date, current_date()) > d.date
    join {{ active_snapshot('card_user_snapshot') }} u
        on u.contractor_id = c.contractor_profile_id
    join {{ active_snapshot('cards_snapshot') }} cc
        on cc.card_user_id = u.card_user_id
where
    cc.card_id is not null
order by 
    cc.card_id,
    d.date