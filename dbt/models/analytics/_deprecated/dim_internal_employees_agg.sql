-- dim_internal_employees_agg.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['weekly'],
    enabled = false
) }}


with date_base as ( -- import date values for date spine
    select distinct to_char(date, 'YYYY-MM') as month
    from {{ ref('dim_date') }}
),

employee_ranges as ( -- getting a range of months for each employee
    select
        engage_org_profile_id,
        to_char(start_date, 'yyyy-mm') as start_month,
        -- coalesce to handle null end_date, in which case we use the current date as employment continues
        to_char(coalesce(end_date, current_date()), 'yyyy-mm') as end_month
    from {{ ref('int_deel_employees') }}
),

recursive_months (engage_org_profile_id, month, end_month) as ( -- recursive CTE to get all months for each employee
    select
        engage_org_profile_id,
        start_month as month,
        end_month
    from employee_ranges
    union all
    select
        recursive.engage_org_profile_id,
        to_char(to_date(recursive.month, 'yyyy-mm') + interval '1 month', 'yyyy-mm'),
        recursive.end_month
    from recursive_months as recursive
    -- base case is when the month is the same as the end_month
    where recursive.month < recursive.end_month
),

monthly_counts as ( -- count employees for each month
    select
        count(engage_org_profile_id) as employee_count,
        month
    from recursive_months
    group by month
),

final as ( -- join with date spine to fill in missing months
    select
        date_base.month,
        coalesce(monthly_counts.employee_count, 0) as employee_count
    from date_base
        left join monthly_counts
            on date_base.month = monthly_counts.month
    -- filtering to only include months from 2018-10 to the month before the current month
    where
        date_base.month < to_char(current_date(), 'yyyy-mm')
        and date_base.month >= '2018-10'
)

select * from final
