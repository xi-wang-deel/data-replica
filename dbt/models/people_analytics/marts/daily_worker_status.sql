-- daily_worker_status
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with worker_dates as (
    SELECT
        d.calendar_date,
        core.worker_id,
        core.preferred_name,
        core.department,
        core.department_top_level,
        core.start_date,
        core.end_date,
        -- Calculate historical status based on the calendar_date instead of CURRENT_DATE()
        case
            when core.start_date > d.calendar_date then 'FUTURE START'
            when core.start_date <= d.calendar_date 
                and (
                    (core.end_date is null) 
                    or core.end_date > d.calendar_date
                ) then 'ACTIVE'
            when core.start_date = core.end_date and core.end_date = d.calendar_date then 'NEVER_STARTED'
            else 'TERMINATED'
        end as historical_worker_status,
        core.worker_status as current_worker_status,
        core.termination_category,
        core.termination_type,
        core.termination_impact,
        case
            when core.end_date = d.calendar_date then 1
            else 0
        end as is_termination_date
    from {{ ref('dim_deel_dates') }} as d
        inner join {{ ref('im_worker_profile') }} as core
            on
                d.calendar_date >= dateadd(month, -1, core.start_date)
                and (core.end_date is null or d.calendar_date <= dateadd(month, 1, core.end_date))
),

daily_revenue as (
    select
        revenue_date,
        sum(revenue_in_usd) as total_daily_revenue
    from {{ ref('fact_revenues_base') }}
    group by revenue_date
),

daily_active_workers as (
    select
        calendar_date,
        count(distinct worker_id) as active_worker_count
    from
        worker_dates
    where
        historical_worker_status = 'ACTIVE'
    group by
        calendar_date
),

revenue_per_worker as (
    select
        d.revenue_date,
        d.total_daily_revenue,
        w.active_worker_count,
        case
            when w.active_worker_count > 0
                then d.total_daily_revenue / w.active_worker_count
            else 0
        end as revenue_per_worker
    from
        daily_revenue as d
        left join
            daily_active_workers as w
            on d.revenue_date = w.calendar_date
),

final as (
    select
        wd.calendar_date,
        wd.worker_id, 
        wd.department,
        wd.department_top_level,
        wd.preferred_name,
        wd.current_worker_status,
        wd.historical_worker_status,
        wd.is_termination_date,
        wd.termination_type,
        wd.termination_impact,
        wd.termination_category,
        case when wd.historical_worker_status = 'ACTIVE' then 1 else 0 end as is_active,
        case when wd.historical_worker_status = 'FUTURE START' then 1 else 0 end as is_future_start,
        case when wd.is_termination_date = 1 then 1 else 0 end as is_terminated,
        coalesce(rpw.revenue_per_worker, 0) as daily_revenue_per_worker
    from
        worker_dates as wd
        left join
            revenue_per_worker as rpw
            on wd.calendar_date = rpw.revenue_date
)

select
    {{ dbt_utils.generate_surrogate_key(['worker_id','calendar_date']) }} as unique_key,
    *
from final
