-- im_daily_workers
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

with date_spine as (

    select dateadd(day, seq4(), to_date('2022-01-01')) as calendar_date
    from table(generator(ROWCOUNT => 2000))
    where dateadd(day, seq4(), to_date('2022-01-01')) <= dateadd(year, 1, current_date())
),

core_data as (

    select
        worker_id,
        start_date,
        end_date
    from {{ ref('im_worker_profile') }}
),

final as (
    select
        d.calendar_date,
        c.worker_id,
        -- Active flag
        (d.calendar_date >= c.start_date and (c.end_date is null or d.calendar_date <= c.end_date)) as is_active,
        -- Terminated flag (employee has been terminated but we're not showing dates after termination)
        (c.end_date is not null and d.calendar_date = c.end_date) as is_terminated,
        -- Not started yet flag
        (d.calendar_date < c.start_date) as not_started_yet,
        -- Termination day flag for aggregation purposes
        (c.end_date is not null and d.calendar_date = c.end_date) as is_termination_day,
        -- First day flag
        (d.calendar_date = c.start_date) as is_first_day
    from date_spine as d
        inner join core_data as c
        -- Only include relevant dates: either within employment period or the specific start/end dates
            on
                (d.calendar_date >= c.start_date and (c.end_date is null or d.calendar_date <= c.end_date))
                or d.calendar_date = c.start_date  -- Include start date
                or (c.end_date is not null and d.calendar_date = c.end_date)  -- Include termination date
    order by c.worker_id, d.calendar_date
)

select *
from final
