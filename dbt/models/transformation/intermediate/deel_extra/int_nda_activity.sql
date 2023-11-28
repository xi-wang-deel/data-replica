{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_extra',
    tags = ['hourly']
) }}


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

ndas as (

    select
        nda_id,
        greatest(client_signed_at, contractor_signed_at) as activated_at,
        contract_id,
        created_at
    from {{ ref('stg_deel_public__ndas') }}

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
        {{ dbt_utils.generate_surrogate_key(['n.nda_id', 'd.date']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        n.nda_id,
        n.activated_at,
        n.contract_id,
        n.created_at,

        o.organization_id
from date_base as d
    left join ndas as n
        on d.date between date(n.activated_at) and current_date()
    left join orgs as o
        on n.contract_id = o.contract_id
)

select *
from final
