-- int_shield_activity.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    schema = 'deel_shield',
    tags = ['hourly']
  )
}}

with date_base as (

    select
        date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where date <= current_date()

),

shield_contracts as (

    select
        contract_id,
        activated_at,
        ended_at,
        created_at
    from {{ ref('int_shield_contracts') }}
),

orgs as (

    select
        c.contract_id,
        bt.organization_id
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('base_team') }} as bt
            on c.team_id = bt.team_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['sc. contract_id', 'd.date']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,

        sc.contract_id,
        sc.activated_at,
        sc.ended_at,
        sc.created_at,

        o.organization_id
    from date_base as d
        left join shield_contracts as sc
            on d.date between sc.activated_at and coalesce(sc.ended_at, current_date())
        left join orgs as o
            on sc.contract_id = o.contract_id
)

select *
from final
