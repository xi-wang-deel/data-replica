-- fact_deel_department_survival_milestones
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with milestone_data as (
    select
        department_tier_2,
        count(worker_id) as total_employees,

        -- Employees who have had the opportunity to reach 90 days
        sum(case when start_date <= dateadd(day, -90, current_date()) or is_terminated = 1 then 1 else 0 end) as eligible_90day,
        sum(case when is_terminated = 1 and duration_days < 90 then 1 else 0 end) as termed_90day,

        -- Employees who have had the opportunity to reach 180 days
        sum(case when start_date <= dateadd(day, -180, current_date()) or is_terminated = 1 then 1 else 0 end) as eligible_180day,
        sum(case when is_terminated = 1 and duration_days < 180 then 1 else 0 end) as termed_180day,

        -- Employees who have had the opportunity to reach 365 days
        sum(case when start_date <= dateadd(day, -365, current_date()) or is_terminated = 1 then 1 else 0 end) as eligible_365day,
        sum(case when is_terminated = 1 and duration_days < 365 then 1 else 0 end) as termed_365day,

        -- Employees who have had the opportunity to reach 545 days
        sum(case when start_date <= dateadd(day, -545, current_date()) or is_terminated = 1 then 1 else 0 end) as eligible_545day,
        sum(case when is_terminated = 1 and duration_days < 545 then 1 else 0 end) as termed_545day,

        -- Employees who have had the opportunity to reach 730 days
        sum(case when start_date <= dateadd(day, -730, current_date()) or is_terminated = 1 then 1 else 0 end) as eligible_730day,
        sum(case when is_terminated = 1 and duration_days < 730 then 1 else 0 end) as termed_730day
    from {{ ref('dim_deel_employees_duration') }}
    group by department_tier_2
),

final as (
    select
        department_tier_2,
        case when eligible_90day > 0 then 1 - (termed_90day / eligible_90day) end as "3_month",
        case when eligible_180day > 0 then 1 - (termed_180day / eligible_180day) end as "6_month",
        case when eligible_365day > 0 then 1 - (termed_365day / eligible_365day) end as "12_month",
        case when eligible_545day > 0 then 1 - (termed_545day / eligible_545day) end as "18_month",
        case when eligible_730day > 0 then 1 - (termed_730day / eligible_730day) end as "24_month",
        total_employees as dept_count
    from milestone_data
    order by "12_month"
)

select * from final
