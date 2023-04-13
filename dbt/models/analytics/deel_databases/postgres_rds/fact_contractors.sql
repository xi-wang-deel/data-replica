{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly']
  )
}}


with date_base as (

    select
        d.date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now

    from {{ ref('dim_date') }} as d
    where date <= current_date()

),

all_contractors as (

    select
        p.profile_id,
        p.created_at,
        p.archived_at

    from {{ ref('dim_profile') }} as p
    where lower(p.profile_type) = 'contractor'

),

active_contractors_per_day as (

    select
        c.day,
        c.contractor_id,
        sum(c.count_milestone_contracts_active) as active_milestone,
        sum(c.count_fixed_contracts_active) as active_fixed,
        sum(c.count_payg_contracts_active) as active_payg,
        active_milestone + active_fixed + active_payg as active_ic_contracts

    from {{ ref('fact_contractor_activity') }} as c
    where c.day <= current_date()
    group by
        1,2
),

final as (

    select
        {{ dbt_utils.surrogate_key(['p.profile_id', 'd.date']) }} as unique_key,

        d.date,
        d.is_month_last_day_or_now,

        p.profile_id as contractor_profile_id,

        iff(coalesce(a.active_ic_contracts, 0) > 0, true, false) as is_active_contractor,

        -- date when the contractor started the sign up process on the platform
        p.created_at as contractor_profile_created_at

    from date_base as d

        -- join to show all the contractors on the platform each day
        left join all_contractors as p
            on d.date between p.created_at and coalesce(p.archived_at, current_date())

        -- join to show whether the contractor is active (i.e. at least 1 active contract) each day
        left join active_contractors_per_day as a
            on d.date = a.day and p.profile_id = a.contractor_id
)

select *
from final
order by
    1 desc
