-- im_daily_workers
{{
  config(
    materialized = 'view',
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
        coalesce(
            d.calendar_date >= c.start_date
            and (c.end_date is null or d.calendar_date <= c.end_date), false
        ) as is_active,

        coalesce(c.end_date is not null and d.calendar_date > c.end_date, false) as is_terminated,
        coalesce(d.calendar_date < c.start_date, false) as not_started_yet
    from date_spine as d
        cross join core_data as c
    order by c.worker_id, d.calendar_date
)

select *
from final
