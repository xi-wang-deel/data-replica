-- im_gap_chart
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

-- Get active workers on Jan 1st with their departments
with jan_workers as (
    select
        worker_id,
        department
    from
        {{ ref('daily_worker_status') }}
    where
        historical_worker_status = 'ACTIVE'
        and calendar_date = '2025-01-01'
),

-- Get planned openings with relevant filters
planned_openings as (
    select
        identifier,
        team_name as department,
        target_hire_month,
        hc_type,
        opening_created_at,
        is_archived
    from
        {{ ref('int_ashby_openings') }}
    where
        is_archived = false
),

-- Combine workers and openings to maintain all records
combined as (
    select
        j.worker_id,
        coalesce(j.department, p.department) as department,
        p.identifier,
        p.hc_type,
        p.target_hire_month,
        p.opening_created_at
    from
        jan_workers as j
        full outer join
            planned_openings as p
            on j.department = p.department
),

-- Convert month names to date values for proper ordering
months as (
    select
        'January' as month_name,
        1 as month_num,
        to_date('2025-01-01') as month_date
    union
    select
        'February' as month_name,
        2 as month_num,
        to_date('2025-02-01') as month_date
    union
    select
        'March' as month_name,
        3 as month_num,
        to_date('2025-03-01') as month_date
    union
    select
        'April' as month_name,
        4 as month_num,
        to_date('2025-04-01') as month_date
    union
    select
        'May' as month_name,
        5 as month_num,
        to_date('2025-05-01') as month_date
    union
    select
        'June' as month_name,
        6 as month_num,
        to_date('2025-06-01') as month_date
    union
    select
        'July' as month_name,
        7 as month_num,
        to_date('2025-07-01') as month_date
    union
    select
        'August' as month_name,
        8 as month_num,
        to_date('2025-08-01') as month_date
    union
    select
        'September' as month_name,
        9 as month_num,
        to_date('2025-09-01') as month_date
    union
    select
        'October' as month_name,
        10 as month_num,
        to_date('2025-10-01') as month_date
    union
    select
        'November' as month_name,
        11 as month_num,
        to_date('2025-11-01') as month_date
    union
    select
        'December' as month_name,
        12 as month_num,
        to_date('2025-12-01') as month_date
)

-- Output with worker_ids and identifiers preserved, and month as a date
select
    c.department,
    c.worker_id,
    c.identifier,
    c.hc_type,
    c.opening_created_at,
    m.month_name,
    m.month_num,
    m.month_date,  -- Added proper date format
    case when c.worker_id is not null then 1 else 0 end as is_jan_1_worker,
    case
        when
            c.hc_type = '2025 Plan'
            and c.opening_created_at > '2024-11-01'
            and c.target_hire_month = m.month_name
            then 1
        else 0
    end as is_planned_hire,
    case
        when
            (c.hc_type = 'Exceptional' or c.hc_type = 'Net New')
            and c.opening_created_at > '2024-11-01'
            and c.target_hire_month = m.month_name
            then 1
        else 0
    end as is_exceptional_hire
from
    combined as c
    cross join
        months as m
order by
    c.department,
    m.month_date  -- Order by date instead of month_num
