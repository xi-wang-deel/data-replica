-- int_equipment_activity.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_extra',
    tags = ['daily']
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
    where date between '2022-01-01' and current_date()

),

hofy_equipments as (

    select
        h.hofy_equipment_id,
        h.delivered_at,
        h.collection_requested_at,
        h.contract_id as hofy_equipment_contract_id,
        h.created_at as hofy_equipment_created_at,
        h.monthly_invoicing_start_date,
        c.contract_type as hofy_equipment_contract_type,
        t.organization_id as hofy_organization_id
    from {{ ref('stg_deel_public__hofy_equipment') }} as h
        left join {{ ref('stg_deel_public__contract') }} as c
            on h.contract_id = c.contract_id
        left join {{ ref('base_team') }} as t
            on c.team_id = t.team_id


),

provided_equipments as (

    select
        p.equipment_id as provided_equipment_id,
        p.type as provided_equipment_type,
        p.equipment_usage_ended_at as provided_equipment_ended_at,
        p.contract_id as provided_equipment_contract_id,
        p.equipment_usage_created_at as provided_equipment_created_at,
        c.contract_type as provided_equipment_contract_type,
        p.organization_id as provided_equipment_organization_id
    from {{ ref('int_provided_equipments') }} as p
        left join {{ ref('stg_deel_public__contract') }} as c
            on p.contract_id = c.contract_id
),

any_equipments as (

    select
        hofy_equipment_id as any_equipment_id,
        delivered_at as activated_at,
        collection_requested_at as deactivated_at,
        hofy_equipment_contract_id as any_equipment_contract_id,
        hofy_equipment_contract_type as any_equipment_contract_type,
        hofy_organization_id as any_equipment_organization_id
    from hofy_equipments

    union

    select
        provided_equipment_id as any_equipment_id,
        provided_equipment_created_at as activated_at,
        provided_equipment_ended_at as deactivated_at,
        provided_equipment_contract_id as any_equipment_contract_id,
        provided_equipment_contract_type as any_equipment_contract_type,
        provided_equipment_organization_id as any_equipment_organization_id
    from provided_equipments

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['d.date','a.any_equipment_id', 'h.hofy_equipment_id', 'p.provided_equipment_id']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        a.any_equipment_id,
        a.activated_at,
        a.deactivated_at,
        a.any_equipment_contract_id,
        a.any_equipment_contract_type,
        a.any_equipment_organization_id,

        h.hofy_equipment_id,
        h.delivered_at,
        h.collection_requested_at,
        h.hofy_equipment_contract_id,
        h.hofy_equipment_created_at,
        h.monthly_invoicing_start_date,
        h.hofy_equipment_contract_type,
        h.hofy_organization_id,

        p.provided_equipment_id,
        p.provided_equipment_ended_at,
        p.provided_equipment_created_at,
        p.provided_equipment_contract_id,
        p.provided_equipment_contract_type,
        p.provided_equipment_organization_id,
        p.provided_equipment_type

    from date_base as d
        left join any_equipments as a
            on d.date between date(a.activated_at) and coalesce(date(a.deactivated_at), current_date())
        left join hofy_equipments as h
            on
                d.date between date(h.delivered_at) and coalesce(date(h.collection_requested_at), current_date())
                and a.any_equipment_id = h.hofy_equipment_id
                and a.any_equipment_contract_id = h.hofy_equipment_contract_id
        left join provided_equipments as p
            on
                d.date between date(p.provided_equipment_created_at) and coalesce(date(p.provided_equipment_ended_at), current_date())
                and a.any_equipment_id = p.provided_equipment_id
                and a.any_equipment_contract_id = p.provided_equipment_contract_id
)

select *
from final
