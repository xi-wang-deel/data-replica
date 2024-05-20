-- int_dpa_agreement_activity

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

dpas as (

    select
        dpa_agreement_id,
        status,
        contractor_signed_at as activated_at,
        contract_id,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__dpa_agreements') }}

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
        {{ dbt_utils.generate_surrogate_key(['dp.dpa_agreement_id', 'd.date']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        dp.dpa_agreement_id,
        dp.contract_id,
        dp.status,
        dp.updated_at,
        dp.activated_at,
        dp.created_at,

        o.organization_id
from date_base as d
    left join dpas as dp
        on d.date between date(dp.activated_at) and iff(dp.status = 'cancelled', date(dp.updated_at), current_date())
    left join orgs as o
        on dp.contract_id = o.contract_id
)

select *
from final
