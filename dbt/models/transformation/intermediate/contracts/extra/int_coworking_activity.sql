--int_coworking_access.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'contracts',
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
    from {{ ref('int_date') }}
    where date <= current_date()

),

coworking_accesses as (

    select
        coworking_accesses_id,
        activated_at,
        cancelled_at,
        contract_id,
        created_at
    from {{ ref('stg_deel_public__coworking_accesses') }}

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
        {{ dbt_utils.generate_surrogate_key(['w.coworking_accesses_id', 'd.date']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        w.coworking_accesses_id,
        w.activated_at,
        w.cancelled_at,
        w.contract_id,
        w.created_at,

        o.organization_id
    from date_base as d
        left join coworking_accesses as w
            on d.date between date(w.activated_at) and coalesce(date(w.cancelled_at), current_date())
        left join orgs as o
            on w.contract_id = o.contract_id
)

select *
from final
