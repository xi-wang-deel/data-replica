-- fact_daily_workers
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

-- Date spine window
with days as (
    select d.calendar_date
    from {{ ref('sat_date') }} as d
    where d.calendar_date between date_trunc('year', dateadd(year, -1, current_date)) and current_date()
),

-- Normalize employment periods by status
workers as (
    select
        d.calendar_date,
        e.worker_id,
        e.termination_type,
        e.termination_impact,
        e.worker_status,
        e.worker_start_date,
        e.tenure_months,
        coalesce(e.termination_end_date, date '2099-12-31') as end_date,
        iff(d.calendar_date = e.worker_start_date, 1, 0) as is_first_day,
        iff(d.calendar_date < end_date and d.calendar_date >= e.worker_start_date, 1, 0) as is_active,
        iff(d.calendar_date = current_date and is_active, 1, 0) as is_active_today,
        iff(d.calendar_date >= end_date, 1, 0) as is_terminated,
        iff(d.calendar_date = end_date, 1, 0) as is_termination_day,

        iff(
            is_active = 1
            and date_trunc('month', d.calendar_date) = d.calendar_date,
            1, 0
        ) as active_beginning_of_month,
        iff(
            is_active = 1
            and date_trunc('quarter', d.calendar_date) = d.calendar_date,
            1, 0
        ) as active_beginning_of_quarter,
        iff(
            is_active = 1
            and date_trunc('year', d.calendar_date) = d.calendar_date,
            1, 0
        ) as active_beginning_of_year,
        iff(
            is_active = 1
            and d.calendar_date = last_day(d.calendar_date, 'month'),
            1,
            0
        ) as active_end_of_month,

        iff(
            is_active = 1
            and d.calendar_date = last_day(d.calendar_date, 'quarter'),
            1,
            0
        ) as active_end_of_quarter,

        iff(
            is_active = 1
            and d.calendar_date = last_day(d.calendar_date, 'year'),
            1,
            0
        ) as active_end_of_year,
        iff(
            is_terminated = 1
            and end_date between dateadd(year, -1, d.calendar_date) and d.calendar_date,
            1, 0
        ) as was_terminated_last_12_months,
        iff(
            is_termination_day = 1
            and date_trunc('month', d.calendar_date) = date_trunc('month', end_date),
            1, 0
        ) as terminated_this_month,
        iff(
            is_termination_day = 1
            and date_trunc('quarter', d.calendar_date) = date_trunc('quarter', end_date),
            1, 0
        ) as terminated_this_quarter,
        iff(
            is_termination_day = 1
            and date_trunc('year', d.calendar_date) = date_trunc('year', end_date),
            1, 0
        ) as terminated_this_year
    from {{ ref('dim_deel_employees_hris_cleaned') }} as e
        cross join days as d
    where
        e.worker_status in ('active', 'terminated')
),

final as (
    select
        calendar_date,
        worker_id,
        worker_status,
        worker_start_date,
        end_date,
        termination_type,
        termination_impact,
        is_active,
        is_active_today,
        is_terminated,
        is_first_day,
        is_termination_day,
        -- Active at beginning of period (propagate to entire period)
        max(active_beginning_of_month) over (partition by worker_id, date_trunc('month', calendar_date)) as was_active_beginning_of_month,
        max(active_beginning_of_quarter) over (partition by worker_id, date_trunc('quarter', calendar_date)) as was_active_beginning_of_quarter,
        max(active_beginning_of_year) over (partition by worker_id, date_trunc('year', calendar_date)) as was_active_beginning_of_year,

        -- Active at end of period (propagate to entire period)
        max(active_end_of_month) over (partition by worker_id, date_trunc('month', calendar_date)) as was_active_end_of_month,
        max(active_end_of_quarter) over (partition by worker_id, date_trunc('quarter', calendar_date)) as was_active_end_of_quarter,
        max(active_end_of_year) over (partition by worker_id, date_trunc('year', calendar_date)) as was_active_end_of_year,
        was_terminated_last_12_months,

        -- Terminations within period (propagate to entire period)
        max(terminated_this_month) over (partition by worker_id, date_trunc('month', calendar_date)) as was_terminated_this_month,
        max(terminated_this_quarter) over (partition by worker_id, date_trunc('quarter', calendar_date)) as was_terminated_this_quarter,
        max(terminated_this_year) over (partition by worker_id, date_trunc('year', calendar_date)) as was_terminated_this_year
    from workers
)

select *
from final
