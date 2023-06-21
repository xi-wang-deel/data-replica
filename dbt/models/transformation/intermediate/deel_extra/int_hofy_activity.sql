
{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_extra',
    tags = ['hofy', 'hourly']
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

hofy_equipments as (

    select
        hofy_equipment_id,
        delivered_at,
        collection_requested_at,
        contract_id,
        created_at,
        monthly_invoicing_start_date
    from {{ ref('stg_deel_public__hofy_equipment') }}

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
        {{ dbt_utils.surrogate_key(['h.hofy_equipment_id', 'd.date']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        h.hofy_equipment_id,
        h.delivered_at,
        h.collection_requested_at,
        h.contract_id,
        h.created_at,
        h.monthly_invoicing_start_date,

        o.organization_id
from date_base as d
    left join hofy_equipments as h
        on d.date between date(h.delivered_at) and coalesce(date(h.collection_requested_at), current_date())
    left join orgs as o
        on h.contract_id = o.contract_id
)

select *
from final
