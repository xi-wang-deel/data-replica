-- base_team_card_mapping.sql

{{ config(
    materialized = "table",
    schema = 'fintech',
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
),

final as (
    select distinct
        d.date,
        cc.card_id,
        c.contractor_profile_id,
        c.team_id
    from
        contractor_team as c
        inner join {{ ref('int_date') }} as d
            on
                c.start_date <= d.date
                and coalesce(c.end_date, current_date()) > d.date
        inner join {{ ref('stg_deel_cards__users') }} as u
            on c.contractor_profile_id = u.contractor_id
        inner join {{ ref('int_deel_card_cards') }} as cc
            on u.card_user_id = cc.card_user_id
    where
        cc.card_id is not null
    order by 2, 1
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['date', 'card_id', 'contractor_profile_id', 'team_id']) }} as unique_key
from final
