--travel_insurance_activity
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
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
    where date <= current_date()

),

travel_insurances as (

    select
        travel_insurance_id,
        status,
        pricing_plan,
        contract_id,
        created_at,
        activated_at,
        cancelled_at
    from {{ ref('stg_deel_public__travel_insurances') }}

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
        {{ dbt_utils.generate_surrogate_key(['t.travel_insurance_id', 'd.date']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        t.travel_insurance_id,
        t.contract_id,
        t.status,
        t.pricing_plan,
        case
            when c.contract_type = 'eor' then 'eor_with_travel_insurance'
            when c.is_shielded = true then 'shield_with_travel_insurance'
        end as contract_type_attached,
        t.activated_at,
        t.cancelled_at,
        t.created_at,

        o.organization_id
from date_base as d
    left join travel_insurances as t
        on d.date between date(t.activated_at) and coalesce(date(t.cancelled_at), current_date())
    left join orgs as o
        on t.contract_id = o.contract_id
    left join {{ ref('fact_contracts') }} c
        on c.contract_id = t.contract_id
)

select *
from final
